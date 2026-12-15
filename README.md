# FindMyBT

**Encontre sinais próximos. Visualize no radar. Aproxime-se com confiança.**

FindMyBT é um app Android feito em Flutter para localizar dispositivos e redes próximas por **Bluetooth** e **Wi‑Fi**, exibindo tudo em um **radar técnico futurista** com estética **dark punk neon**. Em vez de listas frias e difíceis de interpretar, o app transforma sinais ao redor em uma experiência visual clara: você vê o que está perto, acompanha a distância estimada em metros e decide para onde ir.

<p align="center">
  <img src="docs/icone-aplicacao.png" alt="Ícone do FindMyBT" width="180" />
</p>

## Por que usar o FindMyBT?

Perdeu um fone, smartwatch, caixa de som ou quer descobrir quais sinais estão ao seu redor? O FindMyBT ajuda você a identificar emissores próximos em tempo real, com uma interface feita para leitura rápida.

- **Busca por Bluetooth e Wi‑Fi** em uma única tela.
- **Radar visual estilo sonar** para entender a proximidade de forma intuitiva.
- **Distância estimada em metros** (baseada na intensidade do sinal/RSSI).
- **Atualização em tempo real** enquanto o scan está ativo.
- **Filtro rápido por tipo** (Bluetooth/Wi‑Fi) ao tocar nos indicadores.
- **Detalhes do emissor**: nome, ID, RSSI, frequência (quando disponível) e última detecção.
- **Ping sonoro de sonar** com opção de ativar/desativar.
- **Visual dark neon moderno**, pensado para destacar o que importa.

## Como funciona

1. Abra o app e conceda as permissões necessárias.
2. Toque em **INICIAR SCAN**.
3. O FindMyBT detecta emissores Bluetooth e redes Wi‑Fi próximas.
4. Os sinais aparecem no radar e na lista, ordenados por proximidade.
5. Toque em um item (ou em um blip no radar) para ver os detalhes e acompanhar a aproximação.

> A distância exibida é uma **estimativa aproximada** calculada a partir do RSSI. Ela ajuda a orientar a busca, mas não representa medição física exata nem direção real do emissor.

## Destaques da experiência

### Radar de proximidade (fake visual, útil na prática)
O radar mostra o celular no centro e posiciona os sinais detectados em anéis de distância. A posição angular é visual/estável (não indica direção real), enquanto a distância é estimada pelo nível do sinal para facilitar a localização por aproximação.

### Interface feita para ação
- Tema escuro com contraste neon (ciano/magenta/verde-limão)
- Contadores de Bluetooth, Wi‑Fi e total
- Estado de busca visível (ATIVO/STANDBY)
- Mensagens claras para permissões/serviços desligados

## Privacidade e funcionamento

- **Processamento local**: os dados de scan são tratados no próprio aparelho (MVP sem backend).
- **Sem rastreamento em segundo plano**: o scan funciona apenas com o app aberto.
- **Transparência**: o app informa quando permissões ou serviços do sistema são necessários.

## Permissões (Android)

Para funcionar corretamente no Android 12+, o app pode solicitar:

- **Bluetooth** (`BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT`) para localizar dispositivos BLE/Bluetooth.
- **Localização** (`ACCESS_FINE_LOCATION`) pois o Android pode exigir para descoberta de dispositivos próximos.
- **Wi‑Fi/Dispositivos próximos** (`NEARBY_WIFI_DEVICES`, `ACCESS_WIFI_STATE`, etc.) para varredura de redes Wi‑Fi.

## Especificações do projeto

| Item | Valor |
|---|---|
| Nome | FindMyBT |
| Plataforma | Android (MVP) |
| Android mínimo | Android 12+ (API 31) |
| Package | `ia.espalha.findmybt` |
| Framework | Flutter |
| Gerenciamento de estado | Riverpod |
| Futuro | Suporte iOS (planejado) |

## Tecnologias utilizadas

- **Flutter / Dart**
- **flutter_blue_plus** (scan Bluetooth/BLE)
- **wifi_scan** (scan Wi‑Fi)
- **permission_handler** (permissões em runtime)
- **flutter_riverpod** (estado)
- **audioplayers** (ping sonoro do radar)

## Como executar (desenvolvimento)

### Pré-requisitos
- Flutter SDK instalado
- Dispositivo/emulador Android 12+

### Passos
```bash
flutter pub get
flutter run
```

Para gerar um APK de release:

```bash
flutter build apk --release
```

O arquivo gerado ficará em:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Limitações conhecidas

- A estimativa de distância por RSSI varia com obstáculos, interferência, posição do aparelho e tipo do emissor.
- Alguns dispositivos podem não anunciar nome/identificador de forma consistente.
- O scan de Wi‑Fi no Android pode ter restrições de frequência/throttling e depender de serviços/permissões do sistema.
- O radar não indica direção real; ele representa proximidade estimada de forma visual.

## Documentação

A especificação funcional/técnica do projeto está em:

- `docs/especificacao.md`

---

**FindMyBT** — radar inteligente para sinais próximos, com estilo e praticidade.