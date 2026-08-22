llama-server \
  -m ~/models/deepseek-r1-70b-q8/DeepSeek-R1-Distill-Llama-70B-Q8_0-00001-of-00002.gguf \
  -a deepseek-r1-70b \
  --host 0.0.0.0 \
  --port 8080 \
  -c 131072 \
  --temp 0.2 \
  --reasoning-format deepseek \
  --threads 16 \
  --threads-batch 16 \
  -ngl 999 \
  -fa on \
  --cache-type-k q8_0 \
  --cache-type-v q8_0 \
  --mlock \
  --no-mmap \
  --cache-ram 24576 \
  --cache-reuse 256 \
  --no-context-shift \
  -b 1024 \
  --ubatch-size 512 \
  --chat-template-file ~/models/templates/llama-cpp-deepseek-r1.jinja \
  --jinja

#  --chat-template-file ~/models/templates/openai-r1.jinja \

#  --chat-template-file ~/models/templates/pi-openai-tools.jinja \
#  --jinja

#  --chat-template-file ~/models/templates/llama3-pi.jinja \
#  --jinja


#  --jinja \
#  --chat-template-file ~/models/templates/llama-cpp-deepseek-r1.jinja 
