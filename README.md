# App de Denúncias Comunitárias

Aplicativo acadêmico em Flutter que permite registrar problemas urbanos com foto, descrição, localização geográfica e acompanhamento do status. Toda a lógica foi condensada para facilitar a compreensão na disciplina de Dispositivos Móveis, sem sacrificar os requisitos do projeto.

## ✨ Funcionalidades
- Cadastro de denúncias com foto (galeria ou câmera), descrição, categoria e coordenadas.
- Captura da localização atual via GPS ou seleção manual no mapa.
- Lista de denúncias com filtros por categoria e status.
- Mapa interativo mostrando todos os relatos.
- Atualização de status (pendente → em análise → em andamento → resolvido/rejeitado).
- Canal de feedback com nota e comentário.
- Armazenamento local usando `SharedPreferences`.
- Notificações de sucesso/erro por `SnackBar`.

## 🧱 Arquitetura simplificada

```
lib/
├── main.dart                      # Configuração inicial e rotas
├── armazenamento_denuncias.dart   # Estado global + persistência + GPS
└── screens/
    ├── tela_lista_denuncias.dart
    ├── tela_formulario_denuncia.dart
    ├── tela_detalhes_denuncia.dart
    └── tela_mapa_denuncias.dart
```

### ArmazenamentoDenuncias
- `ChangeNotifier` único contendo lista de denúncias, filtros e métodos para CRUD/feedback.
- Persistência direta em JSON usando `SharedPreferences` (`reports_storage_v1`).
- Seed automático com dois exemplos reais de Caxias do Sul.
- Método `solicitarLocalizacaoAtual()` encapsula `geolocator` para o app inteiro.

### Telas
- **TelaListaDenuncias**: `ListView` simples + filtros básicos + acesso rápido ao mapa e formulário.
- **TelaFormularioDenuncia**: campos lineares, seleção de foto via galeria ou câmera, botões "Selecionar no mapa" e "Usar minha localização".
- **TelaDetalhesDenuncia**: exibe informações principais, `ChoiceChip` para alterar status e formulário compacto de feedback.
- **TelaMapaDenuncias**: único mapa do app (`flutter_map`). Exibe marcadores e também funciona em modo seleção, retornando um `LatLng` para o formulário.

## 📦 Dependências
| Pacote | Motivação |
| --- | --- |
| `provider` | Injetar e observar o `ArmazenamentoDenuncias` |
| `shared_preferences` | Persistência local em JSON |
| `image_picker` | Selecionar foto da galeria ou tirar foto com a câmera |
| `geolocator` | Obter coordenadas reais do aparelho |
| `flutter_map` + `latlong2` | Mapa interativo e seleção de pontos |

> Dependências como `google_fonts` e `flutter_local_notifications` foram removidas para manter o foco acadêmico e reduzir complexidade.

## 🚀 Como executar
```bash
flutter pub get
flutter run
```
Na primeira execução o app cria registros de exemplo automaticamente. Use o botão `+` na tela inicial para adicionar novas denúncias.

## ✅ Cobertura dos requisitos (INSTRUCOES.md)
| Requisito | Onde |
| --- | --- |
| Cadastro com foto, descrição e localização | `tela_formulario_denuncia.dart` |
| Mapa interativo com visualização | `tela_mapa_denuncias.dart` (único mapa) |
| Filtros por tipo/status | `tela_lista_denuncias.dart` |
| Sistema de status | `StatusDenuncia` + `ChoiceChip` em detalhes |
| Notificações sobre atualizações | `SnackBar` após criar/atualizar |
| Canal de feedback | Formulário no `tela_detalhes_denuncia.dart` |

## 📚 Arquivos de referência
- `INSTRUCOES.md`: requisitos acadêmicos oficiais.
- `SIMPLIFICACAO.md`: investigação da complexidade anterior e roteiro da simplificação.

## 🇧🇷 Nota sobre nomenclatura

Todo o código foi traduzido para português para facilitar a compreensão acadêmica:
- Classes: `ArmazenamentoDenuncias`, `Denuncia`, `CategoriaDenuncia`, `StatusDenuncia`, `FeedbackDenuncia`
- Telas: `TelaListaDenuncias`, `TelaFormularioDenuncia`, `TelaDetalhesDenuncia`, `TelaMapaDenuncias`
- Métodos: `carregarDenuncias()`, `adicionarDenuncia()`, `solicitarLocalizacaoAtual()`, etc.

Com essa base, basta evoluir o design ou adicionar testes de acordo com a necessidade da disciplina. Bons estudos! 💙

