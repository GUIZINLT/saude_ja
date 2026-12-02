# Changelog

Todas as mudanças relevantes do SaúdeJá ficam registradas aqui.

O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/)
e as versões seguem o [Versionamento Semântico](https://semver.org/lang/pt-BR/).

## [Não lançado]

### Removido

- Licença MIT.

## [1.1.0] - 2026-12-01

### Adicionado

- Botão de tema claro/escuro no canto de cima de todas as telas.
- Tela "Você está sem internet" que cobre o app quando a conexão cai e
  some sozinha quando ela volta (`connectivity_plus`).
- Telas "Serviço fora do ar" e "Sem conexão", com "Tentar novamente",
  quando o servidor cai ou não responde.
- Modo de demonstração no Perfil (só com o mock) para simular essas falhas.
- Componentes `AppStatusView`, `AppPressable` e `AppSideNavigation` no
  design system.
- Layout para web: em tela larga, menu lateral, especialidades numa linha,
  próxima consulta ao lado dos médicos e listas em duas colunas.
- Menu do perfil (avatar no canto de cima): nome, e-mail e plano, com Meu
  perfil, Minhas consultas, Agendar consulta e Sair.
- Perfil com nome completo, nome social, CPF, CNS (cartão do SUS), plano
  de saúde, sexo biológico e tipo sanguíneo. CPF e CNS começam escondidos.
- Campos `socialName`, `cpf`, `cns`, `healthPlan`, `biologicalSex` e
  `bloodType` no usuário da API (`null` em contas novas).
- Edição do perfil: lápis em nome social, e-mail, telefone, plano de
  saúde, CNS e tipo sanguíneo (`PATCH /users/me`).
- Cadastro com CPF (dígitos verificadores conferidos, sem repetir conta),
  data de nascimento e sexo biológico (Feminino ou Masculino). No Perfil,
  a data de nascimento aparece com a idade, só para leitura.
- Protótipo atualizado (`docs/prototipo/`): logo, tema e menu do perfil
  no canto, cadastro com os campos novos e a tela de Perfil.
- Componente `AppLogo`: o mesmo desenho do ícone do app e do site no
  Login, no menu lateral, na tela de abertura e no Sample App. Favicon de
  192 px para a aba ficar nítida.
- Banco de dados local do mock: cadastros, consultas e edições ficam
  salvos no aparelho (`localStorage` na web) e no `tool/mock_db.json` do
  servidor. "Restaurar dados de exemplo" no Modo de demonstração e
  `--reset` no servidor.

### Alterado

- Botões, cards, dias e horários mais interativos: com o mouse por cima
  sobem, ganham sombra e borda verde e mostram o cursor de clique; ao
  toque encolhem, vibram de leve e animam a troca de cor e o carregando.

## [1.0.1] - 2026-11-26

### Corrigido

- Datas dos dados de exemplo relativas ao dia de hoje: a próxima consulta
  de exemplo não fica mais no passado depois de 26/11/2026.

### Alterado

- Ações do CI atualizadas para a v7 (Node.js 24).

## [1.0.0] - 2026-11-25

### Adicionado

- Design system como pacote separado (`packages/saude_ja_design_system`),
  com app de exemplo e testes visuais próprios.
- Tema escuro, seguindo o sistema ou escolhido no Perfil.
- "Esqueci minha senha": pedido de código por e-mail e troca de senha
  (`POST /auth/forgot-password` e `POST /auth/reset-password`).
- Acessibilidade: descrições para leitores de tela, testes das diretrizes
  de contraste, área de toque e rótulos, e telas que se adaptam a fonte
  aumentada.
- Licença MIT e este CHANGELOG.
- Protótipo das telas no repositório (`docs/prototipo/`), em HTML e imagem.

### Alterado

- Cores do tema claro ajustadas para contraste mínimo de 4,5:1: verde
  principal `#137E66`, texto secundário `#5F706A` e erro `#C0392B`.
- `AppColors` e `AppTypography` passam a ficar no tema do Flutter
  (`context.colors`, `context.typography`), com versão clara e escura.
- Nota dos médicos com vírgula (4,9) e textos do Flutter em português.
- `DateChip`, `TimeSlotButton` e `AppButton` crescem com a fonte do
  aparelho em vez de ter tamanho fixo.
- Testes visuais comparam cada componente nos dois temas.

## [0.3.0] - 2026-11-25

### Adicionado

- `HttpApiService`: a mesma API pela rede, escolhida com
  `--dart-define=API=http`.
- Tela de detalhes do médico.
- Remarcar consulta (`PATCH /appointments/{id}/reschedule`).
- Máscara de telefone no Cadastro e telefone formatado no Perfil.
- Carregamento animado (skeleton), parado quando o aparelho pede menos
  animações.
- Sessão salva no aparelho e `GET /users/me`.
- Nome, ícone e tela de abertura próprios.
- GitHub Actions: formatação, análise, testes, cobertura mínima de 85%,
  build web e testes visuais.

### Alterado

- Regras de análise mais rígidas (tipagem estrita, futures, imports).
- Componentes usam apenas tokens (`AppColors`, `AppTypography`,
  `AppSpacing`, `AppRadius`), sem valores soltos.

## [0.2.0] - 2026-11-24

### Adicionado

- Documentação da API (`docs/API.md`) e mock do backend, também como
  servidor HTTP (`tool/mock_server.dart`).
- Telas de Login e Cadastro com ViewModels (`provider`).
- Home com busca, especialidades, próxima consulta e médicos em destaque.
- Agendamento de consultas.
- Abas Consultas (com cancelamento) e Histórico.
- Suporte a web.
- Sample App com todos os componentes e README com prints.

### Corrigido

- `pubspec.lock` alinhado ao SDK do Flutter usado no editor.
- Nomes da tipografia do Sample App em português.

## [0.1.0] - 2026-11-23

### Adicionado

- Estrutura inicial do projeto em MVVM.
- Tokens de cores, tipografia e espaçamentos, tema e componentes básicos
  (`AppButton`, `AppTextField`, `AppCard`, `SpecialtyCard`, `DoctorCard`,
  `AppointmentCard`) com Sample App.

[Não lançado]: https://github.com/GUIZINLT/saude_ja/compare/v1.1.0...HEAD
[1.1.0]: https://github.com/GUIZINLT/saude_ja/compare/v1.0.1...v1.1.0
[1.0.1]: https://github.com/GUIZINLT/saude_ja/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/GUIZINLT/saude_ja/compare/ba424a9...v1.0.0
[0.3.0]: https://github.com/GUIZINLT/saude_ja/compare/91f416a...ba424a9
[0.2.0]: https://github.com/GUIZINLT/saude_ja/compare/1d01217...91f416a
[0.1.0]: https://github.com/GUIZINLT/saude_ja/commit/1d01217
