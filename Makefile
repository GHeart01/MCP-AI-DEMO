# Convenience targets for running the project with a local model.
# Each target runs in the foreground — use a separate terminal for each.

.PHONY: llamacpp proxy app

# 1. Start the llama.cpp model server (backend for CLAUDE_MODEL=qwen2.5-llamacpp)
llamacpp:
	./start-llamacpp.sh

# 2. Start the LiteLLM proxy (Anthropic -> local translation, port 4000)
proxy:
	uv run litellm --config litellm_config.yaml

# 3. Run the chat app
app:
	uv run main.py
