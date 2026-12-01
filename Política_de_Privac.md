# Política de Privacidade — SEXTA-FEIRA (FRIDAY)

**Última atualização:** Novembro de 2026

A sua privacidade é uma prioridade fundamental na arquitetura da **SEXTA-FEIRA (FRIDAY)**. Esta Política de Privacidade descreve como suas informações e permissões do dispositivo são tratadas durante o uso do aplicativo Android.

---

## 1. Coleta e Armazenamento Local de Dados

A **SEXTA-FEIRA** foi projetada para operar com foco em processamento local e privacidade:

* **Preferências do Usuário:** Informações configuradas por você no aplicativo — como seu nome de tratamento e endereço residencial (*Protocolo Casa*) — são salvas **exclusivamente na memória local do seu dispositivo** (`SharedPreferences`).
* **Zero Coleta em Nuvem:** O aplicativo não possui servidores próprios de banco de dados e **não coleta, armazena ou comercializa** seus dados pessoais externamente.

---

## 2. Microfone e Processamento de Voz

* **Palavra de Ativação (*Wake Word*):** A escuta contínua da palavra de ativação (*"Sexta-feira"*) é executada localmente no aparelho por meio do motor offline **Vosk**.
* **Reconhecimento de Comandos:** Quando ativado, o áudio capturado é processado exclusivamente para transcrever e executar a sua solicitação em tempo real. Nenhum arquivo de áudio é gravado, armazenado ou compartilhado.

---

## 3. Permissões do Dispositivo

O aplicativo solicita apenas as permissões estritamente necessárias para executar os protocolos acionados por você:

* **Contatos (`READ_CONTACTS`):** Utilizada exclusivamente sob demanda quando você solicita o envio de mensagens via WhatsApp por comando de voz, permitindo localizar o destinatário na sua agenda.
* **Câmera / Lanterna (`CAMERA`):** Utilizada apenas para acionar o flash LED (*"Ligar lanterna"*) ou abrir o aplicativo de câmera nativo quando solicitado.
* **Modificação de Configurações de Áudio e Rádio:** Utilizada para ajustar o volume de mídia e abrir os ajustes de Bluetooth do aparelho.
* **Acesso à Internet (`INTERNET`):** Utilizada para carregar pesquisas solicitadas por você no navegador embutido do aplicativo e acionar rotas ou mídias em aplicativos integrados.

---

## 4. Pesquisas na Web e Serviços de Terceiros

* **Navegador Embutido:** Ao solicitar uma pesquisa na web, o termo pesquisado é carregado diretamente na janela de navegação interna do aplicativo para exibição e leitura dos resultados.
* **Integrações Nativas (*Android Intents*):** Comandos que acionam aplicativos externos (como Google Maps, WhatsApp, Google Agenda, YouTube Music ou aplicativos bancários) transferem a ação diretamente para o respectivo aplicativo instalado no seu aparelho, sujeito às políticas de privacidade de cada plataforma.

---

## 5. Segurança e Exclusão de Dados

Como todos os dados de configuração permanecem armazenados localmente no seu dispositivo Android, você tem controle total sobre eles e pode alterá-los a qualquer momento na tela de **Configurações** ou removê-los completamente ao limpar os dados do aplicativo ou desinstalá-lo.

---

## 6. Alterações nesta Política

Esta Política de Privacidade pode ser atualizada periodicamente para refletir melhorias técnicas ou novos recursos do aplicativo. A data da última revisão estará sempre indicada no topo deste documento.

---

## 7. Contato

Em caso de dúvidas, sugestões ou solicitações relacionadas à privacidade, entre em contato com o desenvolvedor:

* **Desenvolvedor:** Paulo Miguel Leão Brilhante
* **Repositório Oficial:** [github.com/pmiguelbrilhante-gif/Friday](https://github.com/pmiguelbrilhante-gif/Friday)