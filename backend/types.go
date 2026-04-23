package main

type Message struct {
	Role    string `json:"role"`
	Content string `json:"content"`
}

type ChatRequest struct {
	Messages []Message `json:"messages"`
}

type LlamaRequest struct {
	Model       string    `json:"model"`
	Messages    []Message `json:"messages"`
	Temperature float64   `json:"temperature"`
	Stream      bool      `json:"stream"`
	MaxTokens   int       `json:"max_tokens"`
	Stop        []string  `json:"stop"`
}

type Settings struct {
	Temperature  float64 `json:"temperature"`
	SystemPrompt string  `json:"system_prompt"`
}
