# PVAI Sem Dor — App (Flutter)

Aplicativo móvel do projeto **Paranavaí Sem Dor** (Prefeitura de Paranavaí + UNIPAR),
para paciente e médico. Integra o **mesmo backend NestJS** do painel web
(`../back-nest`) — nada de API nova onde já existe.

- **Backend:** `https://prefeitura.back.renannardi.com` (NestJS + Prisma/Postgres)
- **Auth mobile:** JWT Bearer (`POST /auth/login` com `{ cpf, password }`)
- **Marca:** azul institucional `#1D4ED8` · Material 3 · claro/escuro
- **Package Android:** `com.pvai` · **Firebase project:** `pvai-ab7eb`

---

## Como rodar

Este diretório contém apenas `lib/` + `pubspec.yaml` (o código Dart). As pastas
de plataforma (`android/`, `ios/`) ainda precisam ser geradas — o Flutter não
estava instalado quando o app foi iniciado.

```bash
# 1. Instale o Flutter SDK (stable) e confirme:
flutter --version

# 2. Neste diretório, gere as plataformas SEM sobrescrever o lib/:
flutter create . --org com.pvai --platforms=android,ios --project-name pvai_sem_dor

# 3. Dependências
flutter pub get

# 4. Firebase (push): coloque o google-services.json em android/app/ e rode
flutterfire configure --project=pvai-ab7eb
#    (gera lib/firebase_options.dart; ajuste main.dart p/ Firebase.initializeApp(options: ...))

# 5. Rodar
flutter run --dart-define=API_BASE_URL=https://prefeitura.back.renannardi.com
```

> Sem o passo 4, o app **roda normalmente** — apenas o push fica desligado
> (a inicialização do Firebase é protegida por try/catch em `main.dart`).

---

## Arquitetura

Estrutura *feature-first* com Riverpod + go_router + Dio.

```
lib/
  core/
    config/app_config.dart        # base da API (dart-define)
    theme/                        # design system azul (light/dark + cores de saúde)
    network/dio_client.dart       # Dio + interceptor Bearer + 401 -> logout
    storage/token_store.dart      # access token + perfil (flutter_secure_storage)
    push/push_service.dart        # FCM + notificações locais + /push/subscribe
    router/app_router.dart        # redirect por papel (paciente/médico)
    providers.dart                # dio, tokenStore, pushService
  features/
    auth/                         # login, cadastro, sessão (100% no backend real)
    appointments/domain/          # Appointment (+ modalidade presencial/remoto)
    attendances/domain/           # Prescription (medication/dosage/frequency/duration/instructions)
    patient/ doctor/ shared/      # shells de navegação por papel
```

### Autenticação
- `POST /auth/login` → `{ access_token, user }`. O token vai em
  `Authorization: Bearer` em toda requisição (aceito pelo `MenuPermissionGuard`).
- `POST /auth/register` → auto-cadastro do paciente.
- Sessão reidratada ao abrir via `POST /auth/validate` + perfil em cache seguro.
- Redirecionamento por `user.type`: `MEDICO → /doctor`, demais → `/patient`.

---

## Mapa de integração (reaproveitado do backend)

| Recurso no app | Endpoint existente | Observação |
|---|---|---|
| Login / cadastro | `POST /auth/login`, `POST /auth/register` | JWT Bearer |
| Agenda / atendimentos | `GET/POST /appointments`, `PUT /appointments/:id/status` | — |
| Atendimento clínico | `POST /attendances`, `.../from-appointment/:id` | `diagnosis`/`treatment` = descrição p/ paciente |
| **Prescrição** | `POST /attendances/:id/prescriptions` | campos idênticos ao design |
| Anexos do atendimento | `AttendanceAttachment` | base para exames enviados |
| Formulários de dor | `GET /forms`, `POST /forms/:id/responses` | screening já existe |
| Notificações | `GET /notifications`, `POST /push/subscribe` | FCM via firebase-admin |

---

## Privacidade (requisitos do cliente)

1. **Notas privadas do médico → só no dispositivo.** O app **não** envia as
   anotações livres para `MedicalNote` no servidor; elas ficam em banco local
   cifrado (`sqflite_sqlcipher`). O que vai ao servidor é apenas o que o
   paciente precisa ver (descrição geral + prescrições).
2. **Push sem dado clínico.** O payload do FCM carrega só id/rótulo genérico; o
   conteúdo sensível é buscado cifrado quando o app abre.

---

## Backend estendido (já implementado em `../back-nest`)

As lacunas foram criadas no backend (mudanças **aditivas**, não quebram o web):

1. **Modalidade e local da consulta.** `Appointment` ganhou `modality`
   (`Presencial|Remoto`), `location` e `meetingUrl`. Enviados no
   `POST/PUT /appointments`. O app já lê as colunas reais (fallback ao antigo
   `[MOD:][LOC:]` em `notes` para registros antigos).
2. **Solicitação de exames.** Novo módulo `exam-requests`:
   | Método | Rota | Uso |
   |---|---|---|
   | `POST` | `/exam-requests` | médico solicita 1..N exames (`items[]`), vincula ao retorno (`appointmentId`) |
   | `GET`  | `/exam-requests/mine` | paciente lista seus exames |
   | `GET`  | `/exam-requests?patientId=&status=` | médico lista/filtra |
   | `POST` | `/exam-requests/:id/result` | paciente envia resultado (`resultUrl` do storage) |
   | `PATCH`| `/exam-requests/:id/status` | médico marca `Avaliado` |
   Push automático: paciente é avisado ao ser solicitado; médico, ao receber o resultado.

### Migração (rodar uma vez, aplica as mudanças no banco)
```bash
cd ../back-nest
npx prisma migrate dev --name add_exam_requests_and_appointment_modality
# (produção) npx prisma migrate deploy
```
> Já rodei `prisma generate` + `nest build` (compila). **Falta só aplicar a
> migração** — não a executei para não alterar seu banco.

### Fluxo "finalizar atendimento" (orquestrado pelo app)
1. `POST /attendances/:id/prescriptions` (uma por medicamento)
2. `PUT /attendances/:id` com `treatment` = descrição geral + `status: Concluido`
3. `POST /appointments` com `modality`, `location`/`meetingUrl`, `originAttendanceId` (retorno)
4. `POST /exam-requests` com `appointmentId` do retorno (exames a entregar)

---

## Roadmap / progresso

**✅ Fundação (Fase 0):** design tokens (`core/theme/dimens.dart`), widgets base
em `shared/widgets` (AppButton, AppTextField, AppCard, StatusPill, PainScale,
InfoBanner, LabeledValue, SectionLabel, AppScreenHeader), feedback em
`shared/feedback` (SnackBars, EmptyState, ConfirmDialog, AsyncView). Barril:
`shared/shared.dart`.

**✅ Contratos (Fase 2):** model `Attendance` + repositórios finos
(`appointments`, `attendances`, `exams`, `forms`) sobre o Dio, um método por rota.

**✅ Paciente (Fase 3):** Início · Formulários (lista) · Responder formulário ·
Atendimentos (lista) · Detalhe do atendimento · Minhas prescrições · Enviar exames ·
Perfil. Abas: Início / Formulários / Atendimentos / Perfil; sub-telas via push.

> **2 pontos a confirmar no backend:** (a) payload de envio de formulário
> (`forms_repository.submit`); (b) upload do resultado de exame
> (`exams_repository.sendResultFile` — multipart na rota de resultado).

**⏳ Médico (Fase 4):** Agenda · Ficha/respostas do paciente · Notas privadas
(device-only) · Finalizar atendimento · Solicitar exames · Agendar retorno · Config.
Shell ainda com placeholders.

**⏳ Push (Fase 5) · Segurança (Fase 6) · QA (Fase 7).**

Referência visual: PNGs em `design/` (fonte da verdade por tela).
