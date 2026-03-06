# Arquitetura do Projeto

Este projeto foi refatorado para seguir o padrão **Feature-First** com princípios de **Clean Architecture**.

## Diagrama de Fluxo

```mermaid
graph TD
    UI[Presentation (UI)] --> VM[ViewModel (State Management)]
    VM --> Repo[Repository Interface (Domain)]
    RepoImpl[Repository Implementation (Data)] -.-> Repo
    RepoImpl --> Remote[Remote DataSource]
    RepoImpl --> Local[Local DataSource]
    
    subgraph Domain Layer
        Repo
        Entities
    end
    
    subgraph Data Layer
        RepoImpl
        Remote
        Local
        Models
    end
    
    subgraph Presentation Layer
        UI
        VM
    end
```

## Estrutura de Pastas (Feature-First)

A estrutura foi organizada focando na feature `todos`, permitindo escalabilidade. Se novas features forem adicionadas (ex: `auth`, `settings`), elas terão sua própria pasta em `features/`.

```
lib/
├── core/                   # Utilitários globais, erros, temas, etc.
│   └── errors/
├── features/
│   └── todos/              # Feature "Todos"
│       ├── data/           # Camada de Dados (Implementação)
│       │   ├── datasources/ # Fontes de dados (API, Local Storage)
│       │   ├── models/      # Modelos de dados (DTOs, JSON parsing)
│       │   └── repositories/# Implementação dos repositórios
│       ├── domain/         # Camada de Domínio (Regras de Negócio)
│       │   ├── entities/    # Entidades puras
│       │   └── repositories/# Contratos (Interfaces) dos repositórios
│       └── presentation/   # Camada de Apresentação
│           ├── manager/     # Gerenciamento de estado (ViewModels/Blocs)
│           ├── pages/       # Telas
│           └── widgets/     # Componentes visuais específicos da feature
├── app_root.dart           # Widget raiz do App
└── main.dart               # Ponto de entrada
```

## Decisões de Responsabilidade

### 1. Presentation Layer (UI & ViewModel)
- **UI (`pages`, `widgets`)**: Responsável apenas por desenhar a tela e capturar interações do usuário. Não possui lógica de negócio nem faz chamadas diretas a APIs ou armazenamento local. Observa o `ViewModel`.
- **ViewModel (`manager`)**: Gerencia o estado da tela. Recebe ações da UI, comunica-se com o `Repository` (via interface) e atualiza o estado (loading, sucesso, erro). Não conhece widgets nem `BuildContext`.

### 2. Domain Layer
- **Entities**: Classes puras Dart que representam os objetos de negócio (`Todo`).
- **Repositories (Interface)**: Define o contrato de operações que a feature precisa, sem saber como os dados são obtidos. Garante o princípio da inversão de dependência.

### 3. Data Layer
- **Repositories (Implementation)**: Implementa o contrato do domínio. É o único lugar que decide de onde os dados vêm (Remoto ou Local). Orquestra as chamadas aos DataSources.
- **DataSources**:
    - `Remote`: Responsável por chamadas HTTP.
    - `Local`: Responsável por persistência local (SharedPreferences).
- **Models**: Extensões das entidades com capacidades de serialização (JSON), mantendo a camada de domínio limpa de dependências de frameworks externos.

### 4. Core
- Contém código compartilhado e genérico, como definições de erros (`AppError`), que podem ser usados por múltiplas features.
