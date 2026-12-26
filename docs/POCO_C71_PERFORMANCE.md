# POCO C71 / Mali-G57 — perfil DS2

Este perfil altera apenas o arranque do **Dark Souls II** no POCO C71 (`25028PC03G`, codename `serenity`). DS1 e outros aparelhos mantêm o comportamento anterior.

## Decisões aplicadas

- **Driver Vulkan:** usa por padrão o driver Mali fornecido pelo sistema Android. O perfil não injeta a camada/driver Vulkan alternativo selecionado no launcher, pois o log fornecido para o C71 mostrou 5–10 FPS com MaliSX2 0.8.1, enquanto o log de comparação com o driver do sistema chegou ao limite de 30 FPS. Isso é uma hipótese de compatibilidade a validar no aparelho, não uma garantia de FPS.
- **Shaders/pipelines:** mantém a compilação assíncrona já existente (`REX_ASYNC_SHADER_COMPILATION=true`), evita apresentar frames incompletos e permite que pipelines assíncronos usem o caminho sem placeholder síncrono.
- **Espera da GPU do jogo:** mantém a espera por progresso do ring buffer em modo de sono e reduz o intervalo máximo de espera de 1000 para 500 microssegundos. É um compromisso entre latência de despertar e frequência de acordar a CPU.
- **Áudio:** mantém a prioridade já implementada para mixer e stream FMOD.
- **Ritmo de quadros:** mantém o limite real de 30 FPS do presenter.
- **Imagem:** não altera a resolução escolhida no TOML, o percentual de renderização, a escala da interface, o HUD ou a nitidez dos textos.

## Como voltar a usar um driver alternativo

Acrescente esta linha ao arquivo `cvars.txt` da pasta de dados do Bonfire:

```ini
env:BONFIRE_C71_USE_CUSTOM_DRIVER=true
```

Remova a linha para voltar ao driver Vulkan do sistema no DS2 do POCO C71.

## Compilação

O perfil é parte do APK principal; não existe APK de diagnóstico separado. A compilação Release completa ainda exige os diretórios locais que o repositório não versiona: `external/rexglue-sdk`, `generated/`, os assets legais do jogo e os componentes DS1 PC/DS3 exigidos pela configuração Release atual. Não marque o perfil como validado até instalar a APK e medir o DS2 no próprio POCO C71.

## Critério de aceitação no aparelho

- Iniciar o DS2 no mesmo save, zona, orientação, driver do sistema e resolução que geraram o log original.
- Confirmar que o log indica o driver Vulkan Mali do sistema, não MaliSX2.
- Confirmar que o perfil C71 foi ativado e que a espera do ring buffer usa 500 us.
- Comparar FPS médio, 1% low, p95/p99 de frametime, contagem de frames acima de 50 ms, temperatura e consumo de RAM numa sessão de pelo menos 5 minutos.
- Aceitar como ganho somente uma melhoria repetível sem corrupção gráfica, encerramentos, underruns de áudio nem perda de nitidez.

**Meta do projeto:** 25–30 FPS sustentados. Não se considera alcançada até medir no POCO C71 real.
