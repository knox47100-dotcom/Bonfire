# POCO C71 / Mali-G57 — perfil DS2

Este perfil altera apenas o arranque do **Dark Souls II** no POCO C71 (`25028PC03G`, codename `serenity`). DS1 e outros aparelhos mantêm o comportamento anterior.

## Decisões aplicadas

- **Driver Vulkan:** usa por padrão o driver Mali fornecido pelo sistema Android. O perfil não injeta a camada/driver Vulkan alternativo selecionado no launcher, pois o log fornecido para o C71 mostrou 5–10 FPS com MaliSX2 0.8.1, enquanto o log de comparação com o driver do sistema chegou ao limite de 30 FPS. Isso é uma hipótese de compatibilidade a validar no aparelho, não uma garantia de FPS.
- **Shaders/pipelines:** mantém a compilação assíncrona já existente (`REX_ASYNC_SHADER_COMPILATION=true`), evita apresentar frames incompletos e permite que pipelines assíncronos usem o caminho sem placeholder síncrono.
- **Espera da GPU do jogo:** mantém a espera por progresso do ring buffer em modo de sono. Conserva o intervalo padrão do motor (1000 microssegundos); o valor de 500 us foi removido porque era uma hipótese sem benchmark e poderia acordar a CPU mais vezes sem ganho real.
- **Modo sustentado do Android:** para DS2 no C71, solicita `Window.setSustainedPerformanceMode(true)` (Android 7.0+). É apenas uma dica ao firmware, não faz overclock nem ignora limites térmicos; pode não ser suportado e precisa ser comparado em sessões longas, pois alguns fabricantes podem reduzir o pico para favorecer estabilidade.
- **Áudio:** mantém as prioridades FMOD definidas pelo próprio motor; não força `nice` negativo no Android, pois isso pode ser recusado pelo sistema sem `CAP_SYS_NICE`.
- **Ritmo de quadros e ADPF:** mantém o limite real de 30 FPS e alinha também o alvo do Android Dynamic Performance Framework a 30 FPS. Isso evita pedir ao sistema que sostenga 60 FPS quando el perfil está limitando el juego a 30.
- **DS2 em 360p/540p nativos:** o perfil recomendado do C71 usa o preset MINIMUM (360p), porque a telemetria Mali-G57 disponível mostra pressão de memória. Ao escolher 540p, o launcher grava `ds2_render_height=540`; ao escolher 360p, grava `ds2_render_height=360`. Nos dois casos `draw_resolution_percent=100`, para que o próprio DS2 crie alvos de 960×540 ou 640×360 em vez de renderizar a cena em 1280×720 e apenas reduzir a imagem final. O hook redimensiona também alvos de cor/profundidade e pós-processamento; a economia real no T615 ainda precisa ser medida. O TOML reconhece esses modos depois de reiniciar.
- **DRS coerente com a resolução nativa:** quando o C71 usa 360p/540p pelo hook interno do DS2, o launcher não anuncia uma redução dinâmica mínima do host (`souls_drs_min_percent=0`). O DRS do host só diminuiria a imagem de apresentação e não reduziria os alvos 3D do jogo, portanto não economizaria o custo principal da GPU.
- **Interface:** não reduz a escala da interface, HUD ou nitidez dos textos. O preset MINIMUM usa 360p nativo no DS2 para reduzir o custo da cena 3D; 540p pode ser selecionado manualmente.

## Como voltar a usar um driver alternativo

Acrescente esta linha ao arquivo `cvars.txt` da pasta de dados do Bonfire:

```ini
env:BONFIRE_C71_USE_CUSTOM_DRIVER=true
```

Remova a linha para voltar ao driver Vulkan do sistema no DS2 do POCO C71.

## Compilação

Para gerar uma APK Debug nativa que contém DS2 sem compilar DS1/DS1 PC/DS3, consulte [POCO_C71_BUILD_DS2.md](POCO_C71_BUILD_DS2.md) e execute `bash tools/build-poco-c71-ds2-debug.sh` num ambiente Linux x86-64 configurado. O script não baixa nem inclui o XEX do jogo; exige a cópia legal em `assets/ds2/Default.xex`.

O perfil é parte do APK principal; não existe APK de diagnóstico separado. A compilação Release completa ainda exige os diretórios locais que o repositório não versiona: `external/rexglue-sdk`, `generated/`, os assets legais do jogo e os componentes DS1 PC/DS3 exigidos pela configuração Release atual. Não marque o perfil como validado até instalar a APK e medir o DS2 no próprio POCO C71.

## Critério de aceitação no aparelho

- Iniciar o DS2 no mesmo save, zona, orientação, driver do sistema e resolução que geraram o log original.
- Confirmar que o log indica o driver Vulkan Mali do sistema, não MaliSX2.
- Confirmar que o perfil C71 foi ativado e que a espera do ring buffer conserva o padrão de 1000 us.
- Comparar FPS médio, 1% low, p95/p99 de frametime, contagem de frames acima de 50 ms, temperatura e consumo de RAM numa sessão de pelo menos 5 minutos.
- Aceitar como ganho somente uma melhoria repetível sem corrupção gráfica, encerramentos, underruns de áudio nem perda de nitidez.

**Meta do projeto:** 25–30 FPS sustentados. Não se considera alcançada até medir no POCO C71 real.
