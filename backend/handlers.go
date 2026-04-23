package main

import (
	"bufio"
	"bytes"
	"encoding/json"
	"fmt"
	"io"
	"log"
	"net/http"
)

func chatHandler(w http.ResponseWriter, r *http.Request) {
	bodyBytes, err := io.ReadAll(r.Body)
	if err != nil {
		http.Error(w, "failed to read body", http.StatusBadRequest)
		return
	}

	var req ChatRequest
	if err := json.Unmarshal(bodyBytes, &req); err != nil {
		log.Printf("Parse error: %v", err)
		http.Error(w, "invalid request", http.StatusBadRequest)
		return
	}

	appendToHistory(req.Messages...)

	messages := []Message{{Role: "system", Content: currentSystemPrompt}}
	messages = append(messages, history...)

	llamaReq := LlamaRequest{
		Model:       "phi-3",
		Messages:    messages,
		Temperature: currentTemp,
		Stream:      true,
		MaxTokens:   1024,
		Stop:        []string{"---", "<|assistant|>", "<|user|>", "<|system|>"},
	}

	body, err := json.Marshal(llamaReq)
	if err != nil {
		http.Error(w, "failed to build request", http.StatusInternalServerError)
		return
	}

	resp, err := http.Post(llamaURL, "application/json", bytes.NewBuffer(body))
	if err != nil {
		http.Error(w, "failed to reach llama server", http.StatusBadGateway)
		return
	}
	defer resp.Body.Close()

	w.Header().Set("Content-Type", "text/event-stream")
	w.Header().Set("Cache-Control", "no-cache")
	w.Header().Set("Connection", "keep-alive")
	w.Header().Set("Access-Control-Allow-Origin", "*")

	flusher, ok := w.(http.Flusher)
	if !ok {
		http.Error(w, "streaming not supported", http.StatusInternalServerError)
		return
	}

	var assistantReply string
	scanner := bufio.NewScanner(resp.Body)

	ctx := r.Context()
	for scanner.Scan() {
		select {
		case <-ctx.Done():
			log.Println("Client disconnected, stopping stream")
			return
		default:
		}

		line := scanner.Text()
		if line == "" {
			continue
		}

		fmt.Fprintf(w, "%s\n\n", line)
		flusher.Flush()

		if len(line) > 6 && line[:6] == "data: " {
			var chunk map[string]interface{}
			if err := json.Unmarshal([]byte(line[6:]), &chunk); err == nil {
				if choices, ok := chunk["choices"].([]interface{}); ok && len(choices) > 0 {
					if delta, ok := choices[0].(map[string]interface{})["delta"].(map[string]interface{}); ok {
						if content, ok := delta["content"].(string); ok {
							assistantReply += content
						}
					}
				}
			}
		}
	}

	if assistantReply != "" {
		appendToHistory(Message{Role: "assistant", Content: assistantReply})
	}
}

func clearHandler(w http.ResponseWriter, r *http.Request) {
	resetHistory()
	w.WriteHeader(http.StatusOK)
	fmt.Fprintf(w, `{"status":"cleared"}`)
}

func settingsHandler(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		http.Error(w, "method not allowed", http.StatusMethodNotAllowed)
		return
	}

	var s Settings
	body, _ := io.ReadAll(r.Body)
	if err := json.Unmarshal(body, &s); err != nil {
		http.Error(w, "invalid request", http.StatusBadRequest)
		return
	}

	if s.Temperature >= 0 && s.Temperature <= 1 {
		currentTemp = s.Temperature
		log.Printf("Settings updated — temp: %.1f", currentTemp)
	}
	if s.SystemPrompt != "" {
		currentSystemPrompt = s.SystemPrompt
		log.Printf("Settings updated — system prompt")
	}

	w.WriteHeader(http.StatusOK)
	fmt.Fprintf(w, `{"status":"ok"}`)
}
