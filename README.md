# ia-auto

Script de arranque (on-start) para Vast.ai. Al alquilar una GPU con esta plantilla, instala Ollama, descarga el modelo `qwen3-coder:30b` y configura OpenCode para usarlo en local.

También clona el repositorio indicado en la variable de entorno `GITHUB_REPO` usando el token `GITHUB_TOKEN`, guarda el trabajo en GitHub de forma automática y detiene la instancia si pasan 30 minutos sin conexión SSH.

## Uso en Vast.ai

En el *On-start Script* de la plantilla pega esta línea:

```
curl -fsSL https://raw.githubusercontent.com/Javierope2019/ia-auto/main/autoia.sh | bash
```

Define además estas variables de entorno:

- `GITHUB_TOKEN`: un token de GitHub con permiso `repo`
- `GITHUB_REPO`: el nombre del repositorio de trabajo (por ejemplo `proyecto-ia`)
