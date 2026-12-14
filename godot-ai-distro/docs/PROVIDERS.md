# Provedores de IA Gratuitos Suportados

| Provedor | URL base | Modelo padrão | Chave necessária | Limite |
|---|---|---|---|---|
| Groq | api.groq.com/openai/v1 | llama-3.3-70b-versatile | Sim | ~1000 RPD |
| Google Gemini | generativelanguage.googleapis.com | gemini-2.0-flash | Sim | Free tier |
| OpenRouter | openrouter.ai/api/v1 | llama-3.3-70b-instruct:free | Sim | Modelos :free |
| NVIDIA NIM | integrate.api.nvidia.com/v1 | meta/llama-3.3-70b-instruct | Sim | 1000 créditos |
| Cerebras | api.cerebras.ai/v1 | llama-3.3-70b | Sim | Free tier |
| Mistral | api.mistral.ai/v1 | mistral-small-latest | Sim | Free tier |
| Together AI | api.together.xyz/v1 | Llama-3.3-70B-Turbo | Sim | Créditos iniciais |
| Hugging Face | api-inference.huggingface.co/v1 | Llama-3.3-70B-Instruct | Sim (token) | Free tier |
| Cohere | api.cohere.com/v2 | command-r-plus | Sim | Não-comercial |
| Kilo Code | api.kilocode.ai/v1 | gpt-4o-mini | Não | 200 req/hora/IP |
| LLM7.io | api.llm7.io/v1 | gpt-4o-mini | Não | Tier anônimo |
| Freebuff | api.freebuff.page/v1 | deepseek/deepseek-v4-flash | Sim | Free tier (ads) |
| OVHcloud | oai.endpoints.kepler.ai.cloud.ovh.net/v1 | Llama-3.3-70B | Não | 2 RPM/IP |

Todos os endpoints são compatíveis com a API OpenAI (chat/completions).

## Trocar de provedor

No plugin do editor, use o dropdown "Provedor" e ajuste URL/modelo/chave. No AIHelper (autoload), defina a variável de ambiente correspondente.
