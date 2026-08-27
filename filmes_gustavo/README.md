# filmes_gustavo 🎬

Aplicativo Flutter para aluguel de filmes, desenvolvido como parte do workshop de Flutter.  
O projeto demonstra boas práticas de layout, gerenciamento de estado com `Provider`, persistência local com `SQLite`, e integração com `protobuf`.

---

## 🚀 Funcionalidades -

- Exibição de catálogo de filmes com **capa, título, sinopse, ano e diretor**.
- Tela de **aluguel de filmes** (`MoviesRental`) com:
    - Imagem responsiva da capa.
    - Sinopse rolável e selecionável (`SelectableText`).
    - Botões fixos no rodapé para **Cancelar** ou **Alugar**.
- Persistência de dados de aluguel usando `LocalStorageService`.
- Integração com `protobuf` para serialização dos dados de aluguel.
- Gerenciamento de usuário com `UserStore`.

---

## 🛠️ Tecnologias utilizadas

- **[Flutter](ca://s?q=Flutter_framework)** (UI multiplataforma)
- **[Provider](ca://s?q=Flutter_provider_package)** (gerenciamento de estado)
- **[SQLite](ca://s?q=SQLite_no_Flutter)** (armazenamento local)
- **[protobuf](ca://s?q=Protocol_Buffers_no_Flutter)** (serialização de dados)

---

## 📂 Estrutura do projeto
```bash
    lib/
    ├── main.dart                  # Ponto de entrada da aplicação
    ├── src/
    │   ├── external/              # Camada de acesso a dados externos
    │   │   ├── adapters/          # Conversão entre modelos locais e externos
    │   │   │   ├── movie_adapter.dart
    │   │   │   ├── rental_adapter.dart
    │   │   │   └── user_adapter.dart
    │   │   └── datasource/        # Fontes de dados (SQLite, APIs, etc.)
    │   │       ├── movie_data.dart
    │   │       ├── rental_datasource.dart
    │   │       └── user_datasource.dart
    │   │   └── local_storage_service.dart
    │   │
    │   ├── presenter/             # Camada de apresentação (UI + lógica de interface)
    │   │   ├── config/            # Configurações e utilitários visuais
    │   │   │   ├── common_widgets/
    │   │   │   │   ├── custom_text_field.dart
    │   │   │   │   └── custom_colors.dart
    │   │   ├── pages/             # Telas da aplicação
    │   │   │   ├── available_movies.dart
    │   │   │   ├── forgot_password_screen.dart
    │   │   │   ├── login_movies.dart
    │   │   │   ├── movie_management_screen.dart
    │   │   │   ├── movies_rental.dart
    │   │   │   └── user_management_screen.dart
    │   │   └── stores/            # Gerenciamento de estado com Provider
    │   │       ├── movie_store.dart
    │   │       ├── rental_store.dart
    │   │       └── user_store.dart
    │   │
    │   ├── proto/                 # Definições protobuf
    │   │   ├── packages.proto
    │   │   ├── packages.pb.dart
    │   │   ├── packages.pbenum.dart
    │   │   └── packages.pbjson.dart
    │   │
    │   └── domain/ (opcional)     # Regras de negócio e modelos internos
```

---

## 📌 Responsabilidades das camadas

- **external** → comunicação com dados externos (SQLite, APIs, adapters).
- **presenter** → interface gráfica, telas e gerenciamento de estado.
- **proto** → contratos de dados via Protocol Buffers.
- **domain** → lógica de negócio (separação opcional para manter regras independentes da UI).
---

## 🚀 Como executar

1. Clone o repositório:

```bash

   git clone https://github.com/seuusuario/filmes_gustavo.git
   
   flutter pub get
   
   flutter run
   
```
##  Capturas de tela

Tela de login

Catálogo de filmes disponíveis

Tela de aluguel (MoviesRental) com capa responsiva, sinopse rolável e botões fixos

## 🔮 Roadmap
Integração com API externa de filmes (TMDb, IMDb).

Autenticação com Firebase.

Histórico de filmes alugados.

Testes unitários e de widget.

#### Apk do Projeto 

