---
title: "Lacunas e Itens Não Confirmados — Recomendações de Validação com Suporte SEMUSA"
doc_version: "1.0"
date: "08/12/2026"
responsavel: "SEMUSA — Suporte BPA"
classificacao: "Uso interno"
---

# Lacunas e Itens Não Confirmados

Este documento relaciona todos os itens que **não puderam ser confirmados** exclusivamente com fontes oficiais durante a elaboração dos manuais, bem como recomendações de validação junto ao suporte SEMUSA/DATASUS antes de uso em produção.

---

## 1. Lacunas Críticas (Impeditivas ou de Alto Risco)

### 1.1 Versão Real do Firebird em `setup_fire_windows_10.exe`
| Item | Detalhe | Risco | Ação Requerida |
|------|---------|-------|----------------|
| **Versão do Firebird** | O arquivo `setup_fire_windows_10.exe` tem **2.865.169 bytes (≈ 2,7 MB)**. Instaladores oficiais Firebird 3.0.14 (abr/2026) são ~7 MB (Win32) e ~10 MB (x64). Firebird 2.5.9 é ~7 MB. Este tamanho sugere: (a) versão antiga (FB 2.0/2.1), (b) instalador mínimo/customizado (apenas cliente?), (c) build específico DATASUS, (d) arquivo corrompido/incompleto. | **ALTO** — Instalar versão errada/incompatível quebra BPA/SIA. FB 3 não abre bases FB 2.5 sem backup/restore. FB 2.5 não abre bases FB 3. | **VALIDAR OBRIGATORIAMENTE:**<br>1. Executar em VM isolada.<br>2. Após instalação, rodar `isql -z` ou `firebird.exe -z` para confirmar versão exata.<br>3. Comparar hash com instalador oficial baixado do firebirdsql.org.<br>4. Confirmar com SEMUSA se este é o instalador homologado para BPA/SIA atual. |
| **Arquitetura (32 vs 64-bit)** | Não confirmado se o instalador é Win32 ou x64. BPA é aplicação 32-bit (Delphi) e exige `fbclient.dll` 32-bit. Firebird 64-bit fornece `WOW64/fbclient.dll` para compatibilidade, mas deve ser verificado. | **MÉDIO** — Se for 64-bit sem `WOW64` ou se for 32-bit em servidor 64-bit sem WoW64 funcional, BPA não conecta. | Testar em VM: instalar → verificar `C:\Program Files\Firebird\Firebird_<ver>\WOW64\fbclient.dll` e `C:\Windows\SysWOW64\fbclient.dll`. Confirmar conexão BPA. |

### 1.2 Nomenclatura `BPAMAG0501` vs Versão Real do Aplicativo
| Item | Detalhe | Risco | Ação Requerida |
|------|---------|-------|----------------|
| **Versão exibida no sistema** | O arquivo `BPAMAG0501.exe` (25/11/2026) usa nomenclatura legada (`0501` = ano 2005?). Versões recentes usam `BPAMAG2601` (2026/01). A versão real do aplicativo aparece no rodapé (ex.: `02.90` na versão 2020) e no menu Ajuda → Sobre. | **MÉDIO** — Técnicos podem confundir versão do instalador com versão do sistema. Dificulta rastreabilidade de bugs/suporte. | **VALIDAR:** Após instalar `BPAMAG0501.exe`, anotar versão real no rodapé e no "Sobre". Documentar mapeamento `BPAMAG0501` → `versão real X.YZ`. Confirmar com SEMUSA/DATASUS a nomenclatura oficial vigente. |

### 1.3 BDSIA — Confirmação de Que a Extração Gera Arquivos Corretos
| Item | Detalhe | Risco | Ação Requerida |
|------|---------|-------|----------------|
| **Conteúdo da extração** | Fontes oficiais descrevem "executar o BDSIA para extrair tabelas" mas **não listam os arquivos esperados** (quantidade, nomes, extensões). O manual SIA 2019 e Passo a passo 2024 não detalham o conteúdo da pasta extraída. | **MÉDIO** — Extração silenciosa falha (pasta vazia) passa despercebida. Importação no BPA/SIA falha com erros genéricos. | **VALIDAR:** Extrair `BDSIA202611a.exe` em VM → listar arquivos gerados (extensões `.DBF`, `.TAB`, `.C`, `.IDX`, `.FPT`, quantidade). Comparar com BDSIA de meses anteriores. Confirmar com SEMUSA lista esperada. |

---

## 2. Lacunas Operacionais (Procedimentos Não Detalhados nas Fontes)

### 2.1 Atualização do BPA em Estação com Dados — Comportamento Exato do Instalador
| Item | Detalhe | Lacuna | Recomendação |
|------|---------|--------|--------------|
| **Sobrescrita de arquivos de configuração** | Wiki BPA diz: "arquivo de instalação é ao mesmo tempo instalador e atualizador... basta repetir o processo". Não especifica se `bpamag.ini`, aliases, configurações de usuário, caminhos de base são preservados ou resetados. | Não se sabe se atualização apaga configurações locais (caminho da base, aliases, preferências). | Testar em VM: instalar BPA → configurar base em pasta customizada → criar usuário → atualizar com novo `BPAMAG*.exe` → verificar se configurações persistem. Documentar comportamento. |
| **Atualização de estrutura da base (DDL)** | Wiki menciona "mensagens de atualização de base de dados" na 1ª execução após update. Não detalha: (a) se é automático/transparente, (b) se pode falhar, (c) se requer backup prévio obrigatório, (d) se roda em background ou bloqueia UI. | Risco de corrupção se update de DDL falhar no meio (falta energia, kill process). | Validar com SEMUSA: procedimento oficial de backup *antes* de atualização (já no manual), mas confirmar se há script de rollback de DDL ou se `gbak` restore é a única via. |

### 2.2 Importação de BDSIA no SIA — Passo a Passo Exato
| Item | Detalhe | Lacuna | Recomendação |
|------|---------|--------|--------------|
| **Menu/caminho exato no SIA atual** | Manual SIA 2019 e Passo a passo 2024 (PDFs) não foram lidos integralmente (PDFs não renderizados no webfetch). A wiki SIA não tem seção "Importação BDSIA" detalhada. | Não há passo a passo confirmado para importação no SIA (diferente do BPA). | **AÇÃO:** Baixar e ler `Manual-Instalacao-SIA-2019.pdf` e `Passo_a_passo_instalador_SIA.pdf` do FTP DATASUS. Extrair seção "Atualização de tabelas / BDSIA". Atualizar Manual 02. |

### 2.3 Firebird — Configuração `databases.conf` (Aliases) para BPA/SIA em Rede
| Item | Detalhe | Lacuna | Recomendação |
|------|---------|--------|--------------|
| **Alias padrão esperado pelo BPA/SIA** | Firebird QSG3 documenta `databases.conf` com aliases (ex.: `poker = E:\Games\Data\PokerBase.fdb`). BPA/SIA usam conexão via caminho direto ou alias? Não confirmado se o BPA cria/usa alias automaticamente ou se o técnico deve criar. | Configuração incorreta impede conexão remota. | Validar: em instalação BPA em rede, verificar se `databases.conf` no servidor tem entry para a base do BPA. Testar conexão via alias vs. caminho UNC. Documentar procedimento padrão SEMUSA. |

### 2.4 Firebird — Segurança: `WireCrypt`, `AuthServer`, `Providers` para BPA/SIA
| Item | Detalhe | Lacuna | Recomendação |
|------|---------|--------|--------------|
| **Compatibilidade BPA (cliente 32-bit legado) com FB 3.0+ defaults** | FB 3.0 default: `AuthServer = Srp`, `WireCrypt = Enabled`, `Providers = Remote,Engine12,Loopback`. BPA usa `fbclient.dll` 32-bit. Não confirmado se BPA suporta autenticação Srp nativamente ou se requer `Legacy_Auth` / `WireCrypt = Disabled`. | Se incompatível: BPA não conecta, ou conecta inseguro (senha 8 chars, sem criptografia). | Testar em VM: instalar FB 3.0 defaults → instalar BPA → tentar conectar. Se falhar, ajustar `firebird.conf` (`WireCrypt = Disabled`, `AuthServer = Srp, Legacy_Auth`, `UserManager = Srp, Legacy_UserManager`) e documentar exceção. Confirmar com SEMUSA configuração homologada. |

---

## 3. Lacunas de Documentação Oficial (Fontes Não Acessíveis/Incompletas)

| Fonte | Problema | Impacto | Mitigação |
|-------|----------|---------|-----------|
| `BPA_LEIAME.txt` (FTP DATASUS) | Retorna 404 nos caminhos `http://sia.datasus.gov.br/siasus/BPA/BPA_LEIAME.txt` e `ftp://`. | Notas de versão, bugs conhecidos, instruções específicas do release `BPAMAG0501` não disponíveis. | Tentar baixar via cliente FTP real (FileZilla/WinSCP) ou `curl ftp://arpoador.datasus.gov.br/siasus/BPA/BPA_LEIAME.txt`. Solicitar ao SEMUSA/DATASUS. |
| `LERNOTAS.TXT` (FTP DATASUS SIA) | Mesmo problema 404. | Notas do SIA/BDSIA não disponíveis. | Mesmo procedimento acima. |
| `INSTALA.TXT` (FTP DATASUS SIA) | 404. | Instruções oficiais de instalação do SIA (legado) não confirmadas. | Usar PDFs `Manual-Instalacao-SIA-2019.pdf` e `Passo_a_passo_instalador_SIA.pdf` como substitutos. |
| `Manual_Instalacao_FIREBIRD_Win7.pdf` (FTP DATASUS) | PDF não renderizado no webfetch (tipo `application/pdf`). | Procedimento DATASUS legado para Firebird não consultado. | Baixar arquivo via FTP/HTTP direto e ler localmente. |
| `Passo_a_passo_instalador_SIA.pdf` (maio/2024) | PDF não renderizado. | Versão mais recente do procedimento SIA não consultada. | Baixar e ler. Essencial para seção "Importação no SIA" do Manual 02. |
| Wiki SIA (página `/sia/index.php/SIA`) | Retorna 404. | Manual técnico operacional SIA não acessível via wiki. | Usar PDFs do FTP. |

---

## 4. Recomendações de Validação com Suporte SEMUSA

### 4.1 Checklist de Homologação (Executar em Ambiente Controlado/VM)

| # | Teste | Responsável | Critério de Aceite | Status |
|---|-------|-------------|---------------------|--------|
| 1 | Instalar `setup_fire_windows_10.exe` → `isql -z` → confirmar versão Firebird | TI SEMUSA | Versão ≥ 3.0.x (compatível BPA/SIA atual) ou 2.5.x (se bases legadas) | ☐ Pendente |
| 2 | Verificar arquitetura (32/64-bit) e `fbclient.dll` 32-bit em `WOW64`/`SysWOW64` | TI SEMUSA | Cliente 32-bit presente e funcional | ☐ Pendente |
| 3 | Instalar `BPAMAG0501.exe` limpo → 1ª execução → criar base → login `MESTRE`/`A` → configurar gestor/competência → importar `BDSIA202611a.exe` → digitar BPA-C e BPA-I → consistência → backup → exportação | Analista BPA SEMUSA | Todas as etapas completam sem erro; rodapé mostra `202611a` | ☐ Pendente |
| 4 | Atualização BPA: instalar `BPAMAG0501.exe` sobre instalação existente com dados → verificar preservação de base, usuários, configurações, caminho da base | Analista BPA SEMUSA | Dados preservados; versão atualizada; mensagens de update de base OK | ☐ Pendente |
| 5 | Extrair `BDSIA202611a.exe` → listar arquivos gerados → importar no BPA → validar rodapé + digitação | Analista BPA SEMUSA | Extração gera >50 arquivos `.DBF/.TAB/.C`; importação OK; rodapé `202611a` | ☐ Pendente |
| 6 | Importar `BDSIA202611a.exe` no SIA (conforme PDF `Passo_a_passo_instalador_SIA.pdf`) → processar remessa teste | Analista SIA SEMUSA | Importação OK; remessa processada sem erros de tabela | ☐ Pendente |
| 7 | Configurar Firebird em rede: servidor FB + 2 estações BPA (local + remota) → testar conexão, digitação simultânea, exportação | TI + Analista SEMUSA | Conexão estável; sem erros de lock/timeout; desempenho aceitável | ☐ Pendente |
| 8 | Testar `WireCrypt = Enabled` + `AuthServer = Srp` com BPA → se falhar, testar `WireCrypt = Disabled` + `Legacy_Auth` → documentar config homologada | TI SEMUSA | Configuração segura (Srp) funcionando; se não, exceção documentada e aprovada | ☐ Pendente |
| 9 | Backup/Restore completo: `gbak -b` base BPA → `gbak -c` em outra pasta → abrir BPA na base restaurada → validar dados | TI SEMUSA | Restore íntegro; BPA abre; contadores de atendimentos conferem | ☐ Pendente |
| 10 | Rollback simulado: atualizar BPA → falha simulada → restaurar backup `.fbk` + pasta instalação → validar recuperação | TI SEMUSA | Recuperação < 30 min; dados consistentes; sem perda não documentada | ☐ Pendente |

### 4.2 Perguntas Formais para SEMUSA/DATASUS

| # | Pergunta | Contexto |
|---|----------|----------|
| 1 | O arquivo `setup_fire_windows_10.exe` (2,7 MB) é o instalador **homologado** para BPA/SIA atuais? Qual a versão exata do Firebird que ele instala? | Tamanho atípico vs. oficiais (7/10 MB). |
| 2 | Qual a **versão real do aplicativo BPA** correspondente ao instalador `BPAMAG0501.exe` de 25/11/2026? (Ex.: `02.90`, `03.10`, etc.) | Nomenclatura `0501` é legada; rodapé mostra versão real. |
| 3 | O instalador `BPAMAG*.exe` **preserva** `bpamag.ini`, aliases, configurações de usuário, caminho da base ao atualizar? Ou reseta para padrão? | Crítico para atualização em produção. |
| 4 | Existe **lista oficial de arquivos** esperados na extração do `BDSIA<AAAAMM><letra>.exe`? (Quantidade, nomes, extensões). | Validação de extração íntegra. |
| 5 | Qual o **procedimento exato** de importação do BDSIA no **SIA** (versão atual `SIA0610.exe`)? Menu, tela, parâmetros. | Manual 02 baseado em BPA; SIA pode diferir. |
| 6 | Qual a **configuração `firebird.conf` homologada** para BPA/SIA em rede (WireCrypt, AuthServer, Providers, DatabaseAccess, RemoteBindAddress)? | Segurança vs. compatibilidade cliente legado. |
| 7 | Existe **script/ferramenta oficial** para migração de base Firebird 2.5 → 3.0 no contexto DATASUS (além do `gbak` manual)? | Padronização de migração. |
| 8 | Qual a **janela de manutenção recomendada** pelo DATASUS para atualização mensal de BDSIA + BPA? | Alinhamento com cronograma nacional. |
| 9 | Onde obter **`BPA_LEIAME.txt`**, **`LERNOTAS.TXT`**, **`INSTALA.TXT`** atuais? (Links FTP retornam 404 via HTTP). | Notas de release essenciais. |
| 10 | Existe **canal oficial de aviso** (e-mail, lista, portal) para novas versões de BPA, BDSIA, SIA, Firebird homologadas? | Proatividade na atualização. |

---

## 5. Itens para Revisão Futura (Pós-Homologação)

| Item | Gatilho | Ação |
|------|---------|------|
| Atualizar Manual 03 com versão real do Firebird instalado por `setup_fire_windows_10.exe` | Homologação item 1 | Substituir "estimada" por versão confirmada; ajustar telas do instalador se diferirem. |
| Adicionar prints reais das telas do instalador `setup_fire_windows_10.exe` | Homologação item 1 | Capturar em VM e inserir no manual. |
| Documentar mapeamento `BPAMAG####` → versão real do sistema | Homologação item 2 | Tabela no Manual 01. |
| Completar seção "Importação no SIA" do Manual 02 com passos do PDF `Passo_a_passo_instalador_SIA.pdf` | Leitura do PDF | Atualizar Manual 02 seção 5. |
| Incluir `firebird.conf` homologado (anexo ou seção dedicada) | Homologação item 6 | Adicionar ao Manual 03. |
| Criar anexo "Comandos `gbak`/`nbackup`/`gfix` de referência rápida" | Necessidade operacional | Novo arquivo em `manuais/fontes/`. |
| Revisar manuais a cada nova versão homologada (BPA, BDSIA, SIA, Firebird) | Lançamento DATASUS/Firebird | Processo de gestão de mudanças SEMUSA. |

---

## 6. Classificação de Risco Residual

| Manual | Risco Residual Alto | Risco Residual Médio | Observação |
|--------|---------------------|----------------------|------------|
| **01 - BPAMAG0501** | Versão real do app não confirmada; comportamento update in-place não 100% documentado | Extração 7-Zip pode variar consoante AV/permissões | Homologação itens 3, 4 resolve maior parte. |
| **02 - BDSIA202611a** | Importação no SIA não validada; conteúdo extração não listado oficialmente | Revisões `b/c/d` mesmo mês — procedimento de troca não testado | Leitura PDFs SIA + homologação itens 5, 6 resolve. |
| **03 - Firebird** | **Versão/arquitetura do `setup_fire_windows_10.exe` NÃO CONFIRMADA** (crítico); config segurança BPA vs FB 3 defaults não testada | Migração 2.5→3.0 procedimento genérico, não testado com bases DATASUS reais | **Homologação itens 1, 2, 8, 9 é obrigatória antes de uso em produção.** |

---

## 7. Assinatura de Ciência

> **Declaro ciência das lacunas acima e comprometo-me a executar a homologação dos itens críticos antes de autorizar uso em produção.**

| Função | Nome | Assinatura | Data |
|--------|------|------------|------|
| Coordenador TI SEMUSA | | | __/__/____ |
| Analista BPA/SIA SEMUSA | | | __/__/____ |
| DBA / Infraestrutura SEMUSA | | | __/__/____ |
| Gestor de Faturamento SUS | | | __/__/____ |

---