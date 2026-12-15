# Especificação do Projeto — FindMyBT

## 1. Visão geral
Aplicativo mobile desenvolvido em **Flutter**, com foco inicial em **Android** (Android 12 ou superior) e suporte a **iOS** em um futuro distante.  
O objetivo do app é localizar dispositivos/emissores próximos de sinal **Bluetooth** e **Wi‑Fi**, exibindo-os em uma interface de **radar técnico futurista (fake)** com estilo **dark punk neon**, indicando a **distância estimada em metros** do emissor em relação ao celular.

> Observação importante: a “distância” exibida será uma **estimativa aproximada** baseada na intensidade do sinal (RSSI) e em heurísticas. Ela **não** representa medição precisa de distância física nem direção real do emissor.

---

## 2. Objetivos
- Permitir que o usuário encontre dispositivos/emissores próximos (ex.: fones, smartwatch, caixa de som, beacon BLE, redes Wi‑Fi próximas).
- Exibir os dispositivos detectados em uma lista e em um radar visual.
- Mostrar um indicador de proximidade com **distância estimada em metros**.
- Oferecer uma base de código Flutter preparada para expansão futura para iOS.

## 3. Fora de escopo (nesta fase)
- Rastreamento preciso por triangulação/GPS indoor.
- Localização de dispositivos que não estejam anunciando sinal.
- Integração com redes/contas proprietárias (ex.: Find My da Apple, Find My Device do Google).
- Suporte iOS no lançamento inicial (apenas preparação de arquitetura).
- Mapa real geográfico (o radar é uma representação visual local).
- Funcionamento em background (o scan ocorre **somente com o app aberto**).

---

## 4. Público-alvo / Caso de uso
- Usuário que perdeu um acessório Bluetooth próximo (ex.: fone dentro de casa).
- Usuário que quer identificar quais dispositivos/redes estão anunciando sinal ao redor.

---

## 5. Plataformas e identificadores
| Item | Valor |
|---|---|
| Nome do app | **FindMyBT** |
| Package/ID Android | **`ia.espalha.findmybt`** |
| Plataforma inicial | **Android 12+ (API 31+)** |
| Plataforma futura | iOS (futuro distante) |

---

## 6. Funcionalidades (MVP)

### 6.1. Permissões e onboarding
- Tela inicial explicando o objetivo do app.
- Solicitação de permissões necessárias (Android 12+):
  - Bluetooth: `BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT` (e outras se exigidas pelo plugin)
  - Localização: `ACCESS_FINE_LOCATION` (necessária para descoberta/scan em cenários comuns)
  - Wi‑Fi: permissões necessárias para scan (ex.: `NEARBY_WIFI_DEVICES` / localização conforme requisito do sistema/plugin)
- Verificação de serviços ativos:
  - Bluetooth ligado
  - Wi‑Fi ligado
  - Localização ativa (quando exigida pelo sistema)
- Tratamento de estados: permissão negada, serviço desligado, nenhum dispositivo encontrado.

### 6.2. Busca de dispositivos Bluetooth (obrigatório no MVP)
- Iniciar/parar varredura (scan) de dispositivos Bluetooth/BLE próximos.
- Listar dispositivos encontrados com:
  - Nome (ou “Dispositivo desconhecido”)
  - Endereço/ID (quando disponível)
  - Tipo (BLE/Clássico, quando disponível)
  - RSSI (dBm)
  - **Distância estimada (m)**
  - Última vez visto (timestamp)
- Atualização em tempo real enquanto o scan estiver ativo.
- Ordenação por proximidade (mais próximo primeiro).

### 6.3. Busca de emissores Wi‑Fi (obrigatório no MVP)
- Iniciar/parar varredura de redes Wi‑Fi próximas.
- Listar redes/emissores encontrados com:
  - SSID (ou “Rede oculta/desconhecida”)
  - BSSID (quando disponível)
  - RSSI (dBm)
  - Frequência/canal (quando disponível)
  - **Distância estimada (m)**
  - Última vez visto (timestamp)
- Exibição integrada ao radar/lista junto com dispositivos Bluetooth (com identificação do tipo de origem: BT/Wi‑Fi).

> Nota: no Android, o scan de Wi‑Fi possui restrições do sistema (ex.: limitações de frequência/throttling e dependência de localização/serviços ativos). O app deve tratar essas limitações com mensagens claras.

### 6.4. Radar (fake) de proximidade
- Visual de radar circular com o usuário no centro.
- Dispositivos/emissores plotados como pontos/blips no radar.
- Distância no radar baseada na **estimativa em metros** (mapeamento para raio/aneis).
- Ângulo dos blips no radar: **distribuição visual (fake/estável)** por ID (não indica direção real).
- Animação simples de “varredura” do radar para reforçar a metáfora visual.
- Diferenciação visual por tipo (Bluetooth/Wi‑Fi) usando cores/ícones no estilo neon.
- Toque em um blip para destacar o dispositivo e ver detalhes.

### 6.5. Tela de detalhes do emissor
- Exibir informações do dispositivo/rede selecionado.
- Indicador de proximidade em tempo real com **distância estimada em metros**.
- Exibir RSSI atual e último horário de detecção.
- Botão de “Acompanhar” (fixar emissor no radar/lista).

### 6.6. Controles de busca
- Botão único para iniciar/parar busca (Bluetooth + Wi‑Fi).
- Indicador de status da varredura (ativo/parado).
- Filtros simples (opcional no MVP, desejável): tipo (BT/Wi‑Fi), texto por nome/SSID.

---

## 7. Requisitos não funcionais
- **Plataforma:** Android 12+.
- **Execução:** funcionamento apenas em **foreground** (com o app aberto).
- **Desempenho:** UI responsiva durante o scan; atualização de lista/radar sem travamentos.
- **Privacidade:** processamento local, sem envio de dados para servidores no MVP.
- **Confiabilidade:** lidar com falhas de permissão/serviços do sistema e limitações de scan do Android.
- **Usabilidade:** interface simples, com estados vazios e mensagens claras.
- **Manutenibilidade:** código organizado por camadas (UI, estado, serviços de scan).

---

## 8. Experiência do usuário (fluxo principal)
1. Usuário abre o app.
2. App exibe onboarding e solicita permissões necessárias.
3. Usuário toca em “Iniciar busca”.
4. App realiza scan de Bluetooth e Wi‑Fi (enquanto aberto).
5. App exibe emissores detectados na lista e no radar, com distância estimada em metros.
6. Usuário seleciona um emissor para ver detalhes e acompanhar a proximidade.
7. Usuário para a busca.

---

## 9. Diretrizes de UI/UX (visual)
- Tema **escuro** (dark) com estética **futurista / dark punk neon**.
- Paleta base sugerida:
  - Fundo: preto/cinza muito escuro
  - Destaques neon: ciano, magenta, verde-limão (com moderação)
  - Estados: amarelo (alerta), vermelho (erro)
- Tipografia legível com aparência técnica/digital.
- Radar com:
  - anéis concêntricos
  - linhas de grade
  - sweep animado
  - glow/neon sutil nos blips e no sweep
- A interface deve priorizar legibilidade (contraste suficiente) apesar do estilo neon.

---

## 10. Abordagem técnica

### 10.1. Stack
- **Flutter** (Dart)
- Gerenciamento de estado: **Riverpod** (sugestão)
- Plugins sugeridos (a confirmar na implementação):
  - Bluetooth/BLE: `flutter_blue_plus`
  - Permissões: `permission_handler`
  - Wi‑Fi scan: `wifi_scan` (ou alternativa compatível)
  - Verificação de serviços/localização: plugin de suporte conforme necessidade

### 10.2. Estimativa de distância (RSSI → metros)
- Usar RSSI recebido no scan para estimar proximidade.
- Fórmula comum (aproximação): `d = 10 ^ ((txPower - RSSI) / (10 * n))`
  - `txPower`: potência de referência (assumida/calibrada por tipo de sinal)
  - `n`: fator de ambiente (ex.: 2.0 espaço aberto; maior em ambientes fechados)
- Como o valor varia por ambiente, o app exibirá **distância estimada em metros** com suavização para reduzir oscilações.
- Suavização recomendada: média móvel/exponencial por emissor.
- Exibir valor com formatação amigável (ex.: `0,8 m`, `3,2 m`, `> 20 m` quando estimativa muito incerta/alta).

### 10.3. Radar (visual)
- Renderização com `CustomPainter` (Canvas) para anéis, grade e blips.
- Mapeamento de distância estimada para raio do radar (com escala configurável).
- Posição angular fake:
  - Gerar ângulo estável por ID do emissor (hash) para evitar “pulos” no radar.
- Atualização periódica da UI (ex.: a cada 500ms–1s) ou por eventos de scan.

### 10.4. Arquitetura sugerida
Estrutura simples por feature/camadas:
- `lib/`
  - `app/` (bootstrap, rotas, tema)
  - `features/scan/`
    - `data/` (serviços de Bluetooth/Wi‑Fi)
    - `domain/` (modelos, cálculo de distância, normalização)
    - `presentation/` (telas, widgets, radar, controllers)
  - `shared/` (widgets/utilitários)

### 10.5. Permissões Android (Android 12+ / API 31+)
Permissões previstas (a validar conforme plugins):
- `android.permission.BLUETOOTH_SCAN`
- `android.permission.BLUETOOTH_CONNECT`
- `android.permission.ACCESS_FINE_LOCATION` (quando necessário para descoberta)
- `android.permission.NEARBY_WIFI_DEVICES` (para scan Wi‑Fi em Android 13+; avaliar compatibilidade e comportamento no alvo)
- `android.permission.ACCESS_WIFI_STATE`
- `android.permission.CHANGE_WIFI_STATE` (se exigido pelo fluxo de scan)

Configuração de projeto:
- `minSdkVersion`/`minSdk` = 31 (Android 12)
- `targetSdk` atualizado conforme Flutter/SDK local

> A implementação final deverá ajustar `AndroidManifest.xml` e o fluxo de runtime permissions conforme os plugins escolhidos.

---

## 11. Riscos e limitações
- RSSI é instável (corpo humano, paredes, interferência) → distância é apenas estimativa.
- Alguns dispositivos não anunciam nome/MAC de forma consistente.
- Restrições do Android podem limitar frequência de scans (especialmente Wi‑Fi).
- Wi‑Fi scan depende de permissões/serviços do sistema e pode variar por fabricante.
- Diferenças entre tipos de emissor (BLE vs Wi‑Fi AP) tornam a estimativa de metros ainda mais aproximada.

---

## 12. Critérios de aceite (MVP)
- App roda em Android 12+ com nome **FindMyBT** e package **`ia.espalha.findmybt`**.
- App solicita permissões corretamente e trata recusas/serviços desligados sem crash.
- Consegue iniciar/parar scan Bluetooth e listar dispositivos próximos.
- Consegue iniciar/parar scan Wi‑Fi e listar redes/emissores próximos.
- Mostra radar com emissores detectados e posição baseada na proximidade estimada.
- Exibe **distância estimada em metros** na lista e/ou detalhes.
- Visual segue o estilo **dark punk neon / radar técnico futurista**.
- Funciona apenas com o app aberto (sem scan em background).

---

## 13. Roadmap sugerido
1. **MVP (Android 12+, Bluetooth + Wi‑Fi):** scan + lista + radar fake + detalhes básicos.
2. **Melhorias:** filtros, favoritos, histórico, suavização avançada de RSSI, calibração de txPower.
3. **Refino de UX:** animações e indicadores neon mais polidos, acessibilidade/contraste.
4. **iOS:** implementar suporte e ajustar permissões/UX para plataforma Apple.

---

## 14. Decisões validadas
- MVP inclui **Bluetooth e Wi‑Fi**.
- Distância exibida em **metros** (estimativa).
- Visual: **radar técnico futurista (escuro), estilo dark punk neon**.
- Scan apenas com o **app aberto**.
- Nome do app: **FindMyBT**.
- Package/ID Android: **`ia.espalha.findmybt`**.
- Plataforma mínima: **Android 12 ou superior**.
