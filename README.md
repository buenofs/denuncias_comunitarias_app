# App de Denúncias Comunitárias

Sistema simples para registro e gestão de denúncias comunitárias urbanas, desenvolvido em Flutter com arquitetura acadêmica simples.

---

## 📋 Índice

1. [Visão Geral](#visão-geral)
2. [Estrutura do Projeto](#estrutura-do-projeto)
3. [🚀 Guia Rápido para Frontend](#-guia-rápido-para-frontend)
4. [Controllers - Como Usar](#controllers---como-usar)
5. [Rotas e Navegação](#rotas-e-navegação)
6. [Entidades e Enums](#entidades-e-enums)
7. [Detalhes Técnicos](#detalhes-técnicos)

---

## Visão Geral

Este projeto foi desenvolvido em **7 etapas**, focando em uma arquitetura simples e funcional. A lógica de negócio, persistência de dados e controllers estão **100% prontos**. 

**O que está pronto:**
- ✅ Banco de dados JSON (shared_preferences) funcionando
- ✅ Lógica de negócio (casos de uso)
- ✅ Controllers com Provider
- ✅ Navegação básica
- ✅ 3 páginas placeholder funcionais

**O que falta fazer:**
- 🎨 Refazer completamente o visual das páginas
- 🎨 Criar widgets customizados
- 🎨 Melhorar UX/UI
- 🎨 Adicionar animações e transições

**O que NÃO deve alterar:**
- ❌ Controllers (a menos que seja necessário)
- ❌ Lógica de negócio (domain/)
- ❌ Repositórios e banco de dados (data/)

---

## Estrutura do Projeto

```
lib/
├── core/                    # Utilitários e erros (vazio por enquanto)
├── domain/                  # Lógica de negócio (NÃO MEXER)
│   ├── entities/           # Entidades (Report, User, Feedback)
│   ├── enums/              # Enums (ReportCategory, ReportStatus)
│   ├── repositories/       # Interface do repositório
│   ├── usecases/           # Casos de uso (lógica de negócio)
│   └── services/          # Interfaces de serviços
├── data/                    # Camada de dados (NÃO MEXER)
│   ├── repositories/       # Implementação JSON (shared_preferences)
│   └── services/          # Serviços mock (localização, notificações)
└── presentation/            # Interface (AQUI TU TRABALHA!)
    ├── controllers/        # Controllers prontos (usar, não alterar)
    ├── pages/             # Telas (pode refazer o visual)
    └── widgets/           # Widgets customizados (criar aqui)
```

---

## 🚀 Guia Rápido para Frontend

### Onde Trabalhar

**Você vai trabalhar principalmente em:**
- `lib/presentation/pages/` - Refazer o visual das 3 páginas
- `lib/presentation/widgets/` - Criar widgets customizados

**As páginas atuais são apenas placeholders funcionais.** Você pode:
- ✅ Apagar todo o layout atual
- ✅ Criar um design completamente novo
- ✅ Adicionar animações, cores, ícones
- ✅ Melhorar a UX

**MAS mantenha:**
- ✅ O uso dos controllers via `Consumer` ou `context.read()`
- ✅ As chamadas aos métodos dos controllers
- ✅ A observação dos estados (isLoading, errorMessage, etc.)

### Exemplo: Como Refazer uma Página

```dart
// ❌ NÃO FAÇA ISSO - Alterar a lógica do controller
class ReportListController {
  void loadReports() {
    // Não altere isso!
  }
}

// ✅ FAÇA ISSO - Refazer apenas o visual
class ReportListPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ReportListController>(
      builder: (context, controller, child) {
        // Aqui você pode criar qualquer layout
        // Cards, GridView, animações, etc.
        // Só mantenha o uso do controller
        return YourBeautifulCustomLayout(
          reports: controller.reports,
          isLoading: controller.isLoading,
          onRefresh: () => controller.loadReports(),
        );
      },
    );
  }
}
```

---

## Controllers - Como Usar

### ReportListController

**O que faz:** Gerencia a lista de denúncias com filtros.

**Propriedades disponíveis:**
- `reports` - Lista de denúncias
- `isLoading` - Se está carregando
- `errorMessage` - Mensagem de erro (null se tudo ok)
- `selectedCategory` - Categoria filtrada
- `selectedStatus` - Status filtrado

**Métodos disponíveis:**
- `loadReports()` - Carrega a lista
- `setCategoryFilter(category)` - Filtra por categoria
- `setStatusFilter(status)` - Filtra por status
- `clearFilters()` - Remove todos os filtros

**Exemplo de uso:**
```dart
Consumer<ReportListController>(
  builder: (context, controller, child) {
    if (controller.isLoading) {
      return CircularProgressIndicator();
    }
    
    if (controller.errorMessage != null) {
      return Text(controller.errorMessage!);
    }
    
    return ListView.builder(
      itemCount: controller.reports.length,
      itemBuilder: (context, index) {
        final report = controller.reports[index];
        return YourCustomCard(report: report);
      },
    );
  },
)
```

### ReportFormController

**O que faz:** Gerencia o formulário de nova denúncia.

**Propriedades disponíveis:**
- `title` - Título digitado
- `description` - Descrição digitada
- `selectedCategory` - Categoria selecionada
- `latitude` / `longitude` - Coordenadas
- `isSubmitting` - Se está enviando
- `errorMessage` - Mensagem de erro

**Métodos disponíveis:**
- `updateTitle(value)` - Atualiza título
- `updateDescription(value)` - Atualiza descrição
- `updateCategory(category)` - Atualiza categoria
- `updateLocation(lat, lng)` - Atualiza localização
- `fillWithCurrentLocation()` - Preenche localização automaticamente (GPS mock)
- `submit(user)` - Envia o formulário
- `reset()` - Limpa o formulário

**Exemplo de uso:**
```dart
Consumer<ReportFormController>(
  builder: (context, controller, child) {
    return Column(
      children: [
        TextField(
          onChanged: (value) => controller.updateTitle(value),
        ),
        DropdownButton(
          value: controller.selectedCategory,
          items: [...],
          onChanged: (value) => controller.updateCategory(value),
        ),
        ElevatedButton(
          onPressed: controller.isSubmitting 
            ? null 
            : () => controller.submit(currentUser),
          child: controller.isSubmitting
            ? CircularProgressIndicator()
            : Text('Enviar'),
        ),
      ],
    );
  },
)
```

### ReportDetailController

**O que faz:** Gerencia os detalhes de uma denúncia.

**Propriedades disponíveis:**
- `report` - Denúncia atual (null se não carregou)
- `isLoading` - Se está carregando
- `isUpdatingStatus` - Se está atualizando status
- `isSendingFeedback` - Se está enviando feedback
- `errorMessage` - Mensagem de erro

**Métodos disponíveis:**
- `loadReport(id)` - Carrega uma denúncia pelo ID
- `updateStatus(newStatus)` - Atualiza o status
- `sendFeedback(rating, comment, user)` - Envia feedback

**Exemplo de uso:**
```dart
// No initState da página
WidgetsBinding.instance.addPostFrameCallback((_) {
  context.read<ReportDetailController>().loadReport(reportId);
});

// No build
Consumer<ReportDetailController>(
  builder: (context, controller, child) {
    if (controller.isLoading) {
      return CircularProgressIndicator();
    }
    
    final report = controller.report;
    if (report == null) {
      return Text('Não encontrado');
    }
    
    return Column(
      children: [
        Text(report.title),
        ElevatedButton(
          onPressed: () => controller.updateStatus(ReportStatus.resolved),
          child: Text('Marcar como Resolvido'),
        ),
      ],
    );
  },
)
```

---

## Rotas e Navegação

O app usa rotas nomeadas. As rotas estão definidas no `main.dart`:

```dart
routes: {
  '/': (context) => ReportListPage(),
  '/new-report': (context) => ReportFormPage(),
  '/report-details': (context) => ReportDetailPage(),
}
```

### Navegar para Nova Denúncia
```dart
Navigator.pushNamed(context, '/new-report');
```

### Navegar para Detalhes
```dart
Navigator.pushNamed(
  context,
  '/report-details',
  arguments: report.id, // Passa o ID como argumento
);
```

### Receber Argumentos na Página de Detalhes
```dart
final reportId = ModalRoute.of(context)?.settings.arguments as String?;
```

---

## Entidades e Enums

### Report (Entidade Principal)

```dart
class Report {
  final String id;
  final String title;
  final String description;
  final ReportCategory category;
  final ReportStatus status;
  final double latitude;
  final double longitude;
  final String? photoPath;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final User createdBy;
  final List<Feedback> feedbacks;
}
```

### ReportCategory (Enum)

Valores disponíveis:
- `buracoNaVia` → label: "Buraco na Via"
- `iluminacaoPublica` → label: "Iluminação Pública"
- `lixoOuEntulho` → label: "Lixo ou Entulho"
- `esgotoOuDrenagem` → label: "Esgoto ou Drenagem"
- `vandalismo` → label: "Vandalismo"
- `outros` → label: "Outros"

**Uso:**
```dart
Text(report.category.label) // Mostra o rótulo em português
```

### ReportStatus (Enum)

Valores disponíveis:
- `pending` → label: "Pendente"
- `underReview` → label: "Em Análise"
- `inProgress` → label: "Em Andamento"
- `resolved` → label: "Resolvido"
- `rejected` → label: "Rejeitado"

**Uso:**
```dart
Text(report.status.label) // Mostra o rótulo em português
```

### User

```dart
class User {
  final String id;
  final String name;
  final String? email;
  final DateTime createdAt;
}
```

### Feedback

```dart
class Feedback {
  final String id;
  final String reportId;
  final int rating; // 1 a 5
  final String? comment;
  final DateTime createdAt;
  final User createdBy;
}
```

---

## Detalhes Técnicos

### Etapa 1: Setup Inicial
- Estrutura de pastas criada
- Dependências: `provider`, `sqflite`, `path_provider`, `sqflite_common_ffi`, `path`
- `main.dart` básico configurado

### Etapa 2: Modelos de Domínio
- **Enums:** `ReportCategory`, `ReportStatus` (com método `label`)
- **Entidades:** `User`, `Report`, `Feedback`
- Classes simples, sem code generation

### Etapa 3: Repositório e Persistência
- **Interface:** `ReportRepository` (abstrata)
- **Implementação:** `JsonReportRepository`
- **Armazenamento:** JSON usando `shared_preferences` (funciona em web, mobile e desktop)
- **Seed:** 3 denúncias de exemplo criadas automaticamente na primeira execução

### Etapa 4: Casos de Uso
- `CreateReportUseCase` - Cria denúncia com validações
- `GetReportsUseCase` - Lista denúncias com filtros
- `GetReportDetailsUseCase` - Busca denúncia por ID
- `UpdateReportStatusUseCase` - Atualiza status
- `SendFeedbackUseCase` - Adiciona feedback

### Etapa 5: Controllers e UI
- **Controllers:** `ReportListController`, `ReportFormController`, `ReportDetailController`
- **Rotas:** 3 rotas nomeadas configuradas
- **Páginas:** 3 páginas placeholder funcionais
- **Provider:** MultiProvider configurado no `main.dart`

### Etapa 6: Serviços
- **LocationService:** Interface para GPS (mock implementado)
- **NotificationService:** Interface para notificações (mock implementado)
- Mocks podem ser substituídos por implementações reais no futuro

### Etapa 7: Testes
- Testes unitários básicos criados
- Comentários didáticos adicionados no código
- Cobertura: entidades, repositório, caso de uso principal

---

## Dicas Importantes

### ✅ Faça
- Use `Consumer<Controller>` para observar mudanças
- Chame `controller.loadReports()` no `initState` quando necessário
- Observe `isLoading` e `errorMessage` para feedback visual
- Mantenha a estrutura de rotas

### ❌ Evite
- Alterar a lógica dos controllers
- Modificar casos de uso ou repositórios
- Mudar a estrutura de rotas sem necessidade
- Criar dependências diretas com repositórios ou use cases

### 💡 Dicas
- Os controllers já fazem toda a lógica necessária
- Basta observar os estados e chamar os métodos
- Use os enums com `.label` para exibir textos em português
- O banco já vem com dados de exemplo (3 denúncias)

---

## Executando o Projeto

```bash
# Instalar dependências
flutter pub get

# Rodar em modo debug
flutter run

# Rodar testes
flutter test
```

---

## Estrutura de Dados

### Tabela `reports`
- Armazena todas as denúncias
- Campos: id, title, description, category, status, latitude, longitude, etc.

### Tabela `feedbacks`
- Armazena avaliações dos usuários
- Relacionada com `reports` via `report_id`

---

**Boa sorte com o frontend! 🎨**

Se tiver dúvidas sobre como usar os controllers, consulte a seção [Controllers - Como Usar](#controllers---como-usar) acima.
