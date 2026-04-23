package main

var currentTemp float64 = 0.7
var currentSystemPrompt string = defaultSystemPrompt

var history []Message

func appendToHistory(messages ...Message) {
	history = append(history, messages...)
	if len(history) > maxHistory {
		history = history[len(history)-maxHistory:]
	}
}

func resetHistory() {
	history = nil
}
