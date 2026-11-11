# Bloco 3 — Implementação, Testes, Handoff e Pitch do Ritmo

## 1. Contexto e continuidade do projeto

Este documento representa o Bloco 3 do projeto semestral da disciplina de Desenvolvimento de Sistemas Web, articulando diretamente o diagnóstico realizado no Bloco 1 e a documentação técnica prevista no Bloco 2. O produto escolhido foi o Ritmo, uma solução mobile multiplataforma para gestão integrada de tempo, tarefas e produtividade docente.

A proposta do Ritmo nasce da necessidade de reduzir a sobrecarga cognitiva enfrentada por professores que precisam alternar entre e-mail institucional, WhatsApp, plataforma AVA, calendário e armazenamento digital para organizar sua rotina. O objetivo principal do bloco é transformar a ideia em uma aplicação funcional, com validação de comportamento, documentação técnica e defesa executiva da solução.

## 2. Objetivo do bloco

O Bloco 3 tem como finalidade consolidar a capacidade de engenharia do grupo por meio de:

- implementação funcional do produto proposto;
- validação por testes e cenários reais de uso;
- elaboração do manual técnico de reprodução e configuração;
- organização do pacote de handoff para manutenção e continuidade do projeto;
- apresentação executiva da solução em formato de pitch comercial.

## 3. Visão geral do produto

O Ritmo é uma ferramenta de organização do trabalho docente, com foco em:

- priorização de tarefas por urgência e importância;
- integração entre calendário, compromissos e atividades pedagógicas;
- acompanhamento da rotina semanal;
- redução da dispersão causada por múltiplas plataformas digitais;
- apoio à tomada de decisão sem sobrecarregar o usuário com excesso de informação.

A solução mantém a identidade visual definida no Bloco 1, com a paleta azul-marinho e dourado, e incorpora os princípios da gestão do tempo e da usabilidade para facilitar a leitura e priorização.

## 4. Arquitetura de implementação

A arquitetura do sistema foi organizada em camadas para manter o código testável, modular e alinhado à Clean Architecture.

### 4.1 Camadas do sistema

1. Apresentação
   - responsável pelas telas e widgets da interface;
   - captura interações do usuário;
   - renderiza o estado atual da aplicação.

2. Gerenciamento de Estado
   - controla o fluxo de dados e reatividade da interface;
   - centraliza o estado da aplicação;
   - facilita a atualização da UI após mudanças de dados.

3. Domínio
   - contém as regras de negócio e entidades do sistema;
   - inclui a lógica de priorização urgente/importante;
   - é independente de Flutter, Firebase e bibliotecas de interface.

4. Dados e Integração
   - conecta a aplicação ao Firebase;
   - engloba autenticação, persistência de dados e sincronização em tempo real.

### 4.2 Stack tecnológica utilizada

- Front-end: Flutter + Dart
- Gerenciamento de estado: Provider / Riverpod
- Gráficos: fl_chart
- Autenticação: Firebase Authentication
- Banco de dados: Cloud Firestore
- Notificações: Firebase Cloud Messaging
- Funções do servidor: Cloud Functions
- Controle de versão: Git/GitHub
- Prototipagem: Figma

### 4.3 Estrutura proposta do código

```text
lib/
  app/
  core/
  data/
    repositories/
    datasources/
  domain/
    entities/
    usecases/
    repositories/
  presentation/
    screens/
    widgets/
    controllers/
  state/
    providers/
    notifiers/
  services/
    firebase/
    notifications/
```

Essa organização permite separar responsabilidades e facilita a manutenção do sistema em diferentes etapas de evolução.

## 5. Funcionalidades implementadas

### 5.1 Login e autenticação

- autenticação por e-mail e senha;
- autenticação por conta Google;
- cadastro inicial do usuário;
- controle de sessão ativa.

### 5.2 Dashboard

- visão geral da rotina do dia;
- tarefas prioritárias em destaque;
- próximos compromissos do calendário;
- indicador de progresso semanal.

### 5.3 Calendário inteligente

- organização por dia, semana e mês;
- cadastro de eventos e atividades;
- reagendamento de compromissos;
- sincronização em tempo real com os dados do usuário.

### 5.4 Gerenciador de tarefas

- criação, edição e exclusão de tarefas;
- classificação por prioridade;
- filtro por disciplina, turma ou categoria;
- marcação de conclusão;
- listagem organizadas pela matriz urgente/importante.

### 5.5 Acompanhamento e métricas

- gráficos de produtividade semanal;
- indicadores de tarefas concluídas;
- comparação entre tempo estimado e tempo realizado;
- acompanhamento de rotina com foco em produtividade e bem-estar.

### 5.6 Notificações e lembretes

- alertas para tarefas próximas do prazo;
- lembretes configuráveis;
- centralização das notificações em um único canal para reduzir dispersão.

## 6. Lógica de priorização

A lógica de priorização foi construída a partir da matriz urgente/importante, inspirada em Covey, e aplicada em regras de negócio da camada de domínio.

Cada tarefa recebe uma pontuação calculada por:

- proximidade do prazo;
- grau de importância definido pelo usuário;
- impacto pedagógico ou institucional da atividade.

Esse cálculo organiza a fila de tarefas e sugere ao professor o que deve ser feito primeiro, reduzindo a dificuldade de priorizar ações em meio a múltiplas demandas.

### Regra de exemplo

- prazo próximo + importância alta = prioridade máxima;
- prazo distante + importância baixa = prioridade baixa;
- tarefa urgente, porém não prioritária no contexto didático = categoria de atenção, mas não de foco principal.

## 7. Metodologia de desenvolvimento

O desenvolvimento foi dividido em etapas progressivas para garantir maior controle, redução de riscos e alinhamento com o cronograma:

1. refinamento do escopo e da proposta de valor;
2. definição dos requisitos de negócio e fluxo de navegação;
3. estruturação da arquitetura e configuração do ambiente;
4. implementação das telas e lógica de domínio;
5. integração com Firebase;
6. testes funcionais e de usabilidade;
7. ajustes finais, documentação e pitch.

## 8. Guia de reprodução e configuração

### 8.1 Requisitos

- Flutter SDK 3.x
- Git
- Conta no Firebase
- Editor de código (VS Code ou Android Studio)
- Emulador Android ou dispositivo físico

### 8.2 Passos para executar o projeto

1. Clone o repositório do projeto:

```bash
git clone <url-do-repositorio>
cd <nome-do-repositorio>
```

2. Instale as dependências:

```bash
flutter pub get
```

3. Configure o Firebase:

- criar projeto no Firebase;
- habilitar Authentication;
- habilitar Firestore;
- configurar Cloud Messaging;
- gerar os arquivos de configuração do Flutter;
- conectar o projeto por meio do FlutterFire.

4. Configure as variáveis e regras do banco:

- ativar autenticação por e-mail e Google;
- definir regras de leitura e escrita conforme o perfil do usuário;
- criar coleções para tarefas, eventos, usuários e métricas.

5. Execute a aplicação:

```bash
flutter run
```

6. Valide o fluxo principal:

- login;
- criação de tarefa;
- edição de tarefa;
- marcação de conclusão;
- visualização do dashboard;
- sincronização em tempo real.

## 9. Plano de testes

A validação foi estruturada em dois pilares: testes automatizados e testes manuais.

### 9.1 Testes unitários

Objetivo: validar a lógica de negócio do sistema, especialmente a priorização de tarefas.

Cenários principais:

- tarefa com prazo próximo e alta importância;
- tarefa com prazo distante e baixa importância;
- tarefa sem prazo e com nível moderado de importância;
- mudança de prioridade após atualização do status do item.

Resultados esperados:

- a tarefa prioritária deve aparecer em primeiro lugar;
- a ordenação deve ser consistente;
- o algoritmo deve responder corretamente às mudanças de dados.

### 9.2 Testes de integração

Objetivo: verificar a comunicação entre interface, estado e banco de dados.

Cenários principais:

- login bem-sucedido;
- criação de nova tarefa;
- atualização de tarefa;
- exclusão de tarefa;
- sincronização após alteração em outra sessão;
- notificação de tarefa próxima do prazo.

### 9.3 Testes de usabilidade

Objetivo: avaliar a clareza da interface e a eficiência do produto para o uso real.

Participantes:

- professores voluntários;
- usuários do contexto docente;
- avaliadores que possam simular rotina de planejamento e acompanhamento.

Critérios observados:

- facilidade de entendimento do dashboard;
- tempo para localizar uma tarefa;
- clareza na diferenciação de prioridades;
- valor percebido da solução na rotina profissional;
- percepção de utilidade e redução de complexidade.

### 9.4 Evidências de validação

A validação é considerada positiva quando:

- o login funciona de forma estável;
- a criação e edição de tarefas ocorrem sem erro;
- a solução responde corretamente às mudanças de prioridade;
- o dashboard transmite a informação sem excesso de elementos;
- a rotina do professor passa a ser mais organizada e clara.

## 10. Resultados e benefícios esperados

A implementação do Ritmo busca entregar resultados concretos para o usuário final:

- menor dispersão entre ferramentas;
- melhor organização da rotina docente;
- redução do esforço de priorização manual;
- maior controle de prazos e compromissos;
- melhoria da produtividade sem perda de foco pedagógico;
- entrega de uma interface mais clara e menos cansativa.

Além disso, a solução reforça o papel da tecnologia como apoio à prática docente, valorizando o professor como protagonista da organização e do planejamento.

## 11. Handoff técnico

O pacote de handoff do projeto deve incluir:

1. documentação da arquitetura;
2. descrição das camadas e responsabilidades;
3. guia de instalação e execução;
4. instruções de configuração do Firebase;
5. lista de funcionalidades entregues;
6. plano de testes;
7. riscos conhecidos e ações de mitigação;
8. histórico de evolução do projeto.

### 11.1 Riscos e mitigação

- risco: falhas de sincronização em tempo real
  - mitigação: validação de listeners e atualização de estado após alterações;

- risco: excesso de informações no dashboard
  - mitigação: simplificação visual e priorização de indicadores mais relevantes;

- risco: baixa aderência de uso
  - mitigação: testes com usuários reais e refinamento da UX;

- risco: falhas na autenticação
  - mitigação: validação de sessão, regras de segurança e monitoramento do Firebase.

## 12. Pitch comercial e apresentação executiva

### Estrutura sugerida da apresentação

1. Resgate da dor observada no Bloco 1
   - o professor lida com excesso de ferramentas e falta de visibilidade da prioridade real.

2. Justificativa da solução
   - o Ritmo centraliza planejamento, tarefas e acompanhamento em uma experiência única e clara.

3. Demonstração prática
   - abrir o app;
   - logar no sistema;
   - criar uma tarefa;
   - visualizar prioridade;
   - observar o dashboard e os indicadores.

4. Avaliação de prontidão para uso real
   - a solução está funcional, com lógica de priorização, sincronização e estrutura modular.

5. Encerramento
   - o produto reduz fricção operacional e agrega valor ao cotidiano docente.

### Roteiro de apresentação (5 minutos)

- 1 min: contextualização da dor e do problema;
- 1 min: justificativa da estratégia e da proposta de valor;
- 2 min: demonstração de uso do app;
- 1 min: fechamento com impacto e diferenciação.

### Critérios de avaliação do pitch

- prontidão e maturidade do produto;
- clareza da comunicação;
- domínio do conteúdo;
- capacidade de convencer a partir da demonstração;
- gestão do tempo e estrutura da apresentação.

## 13. Considerações finais

O Bloco 3 consolida a proposta do Ritmo como solução prática, funcional e alinhada ao contexto docente. O trabalho desenvolvido demonstra que a ideia inicial não era apenas um conceito acadêmico, mas uma alternativa viável para resolver uma dor real do cotidiano profissional.

A junção de pesquisa, arquitetura, implementação e apresentação executiva reforça a importância de pensar o software como produto: não apenas como aplicação técnica, mas como ferramenta útil, compreensível, sustentável e preparada para uso real.

## 14. Entregáveis do bloco

- aplicativo funcional com foco em gestão de tempo e tarefas;
- documentação técnica do processo de implementação;
- manual de reprodução e configuração;
- relatório de testes e validação;
- apresentação executiva do produto;
- evidências de maturidade do sistema para uso real.

## 15. Conclusão

O Ritmo foi desenvolvido como resposta direta ao problema identificado no Bloco 1 e formalizado no Bloco 2. Com foco em gestão integrada da rotina docente, a solução combina tecnologia, usabilidade e priorização inteligente para reduzir overload de trabalho e apoiar a prática pedagógica de maneira mais eficiente.

Este bloco cumpriu o papel de transformar a proposta em um projeto concreto, mensurável e apresentável, encerrando a etapa de implementação com uma base sólida para continuidade e evolução futura.
