package main

import (
	"fmt"
	"log"
	"net/http"
)

func main() {
	http.HandleFunc("/chat", chatHandler)
	http.HandleFunc("/clear", clearHandler)
	http.HandleFunc("/settings", settingsHandler)

	fmt.Println("local_llm backend running on :8081")
	log.Fatal(http.ListenAndServe(":8081", nil))
}
