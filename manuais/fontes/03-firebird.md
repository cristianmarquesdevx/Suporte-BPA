---
title: "Manual de Instalação e Atualização — Firebird para Windows (setup_fire_windows_10.exe)"
doc_version: "1.0"
date: "08/12/2026"
responsavel: "SEMUSA — Suporte BPA"
classificacao: "Uso interno"
---

# Manual de Instalação e Atualização — Firebird para Windows (setup_fire_windows_10.exe)

## Sobre este manual

Este documento descreve os procedimentos para instalação limpa, atualização e configuração do **Firebird SQL Server** no Windows 10/11/Server utilizando o arquivo **`setup_fire_windows_10.exe`**, instalador oficial do Firebird para ambiente Windows.

O Firebird é o **SGBD (Sistema de Gerenciamento de Banco de Dados)** obrigatório para o funcionamento do **BPA Magnético** e do **SIA/SUS**. O BPA e o SIA **não funcionam sem Firebird** instalado, configurado e rodando como serviço na porta padrão **3050/TCP**.

**Público-alvo:** técnicos de TI, DBAs, analistas de infraestrutura, suporte de sistemas DATASUS.

**Nível de detalhe:** passos numerados, checklists, tabelas de solução de problemas, comandos `gbak`/`isql`, referências à documentação oficial Firebird 3 Quick Start Guide.

> ⚠️ **ALERTA DE SEGURANÇA**  
> Os binários do DATASUS/fornecedores **não são assinados digitalmente**. Antes de executar:
> 1. Confira a origem (Firebird oficial: <https://firebirdsql.org/en/server-packages/> ou GitHub Releases; DATASUS: portal/FTP oficial).
> 2. Verifique o **SHA-256** do arquivo contra valor conhecido/confiável.
> 3. Execute como **Administrador** (obrigatório para instalação de serviço Windows).
> 4. **Este arquivo específico (`setup_fire_windows_10.exe`, 2.865.169 bytes) tem tamanho inferior aos instaladores oficiais atuais (Firebird 3.0.14: ~7 MB Win32, ~10 MB x64).** Pode ser versão anterior, build customizada ou empacotamento diferente. **Confirme a versão real após instalação** (`isql -z` ou `firebird.exe -z`).

---

## Identificação do arquivo

| Item | Valor |
|------|-------|
| **Nome do arquivo** | `setup_fire_windows_10.exe` |
| **Descrição** | Instalador oficial do Firebird para Windows 10 (nome genérico) |
| **Tamanho confirmado** | 2.865.169 bytes (≈ 2,7 MB) |
| **SHA-256** | `5D942F12CA5A9296A6C603498D79B0472F034CB90D3A32418CF4D7C2343A230D` |
| **Tipo de instalador** | Windows Executable Installer (NSIS/InnoSetup — confirmar na execução) |
| **Arquitetura provável** | 32-bit (Win32) — roda em WoW64 no Windows 64-bit |
| **Versão Firebird estimada** | 2.5.x ou 3.0.x inicial — **confirmar com `isql -z` após instalar** |
| **Fonte oficial Firebird** | <https://firebirdsql.org/en/server-packages/> • <https://github.com/FirebirdSQL/firebird/releases> |
| **Fonte DATASUS (manual legado)** | `ftp://arpoador.datasus.gov.br/siasus/Documentos/Manual_Instalacao_FIREBIRD_Win7.pdf` |

> ⚠️ **Tamanho atípico:** Instaladores oficiais Firebird 3.0.14 (abr/2026) são ~7 MB (Win32) e ~10 MB (x64). Firebird 2.5.9 é ~7 MB. Este arquivo de ~2,7 MB **pode ser**: (a) versão antiga (Firebird 2.0/2.1), (b) instalador mínimo/customizado, (c) apenas cliente (`fbclient.dll` + ferramentas), (d) corrompido/incompleto. **Valide a versão instalada antes de usar em produção.**

---

## Antes de começar

### Pré-requisitos de sistema

| Requisito | Detalhes |
|-----------|----------|
| **Sistema Operacional** | Windows 10/11 (64-bit), Windows Server 2016/2019/2022. Firebird 3.0+ requer Windows 7 SP1+. |
| **Arquitetura** | 64-bit OS recomendado. Firebird 32-bit roda via WoW64; Firebird 64-bit nativo em x64. |
| **Permissões** | **Administrador local** obrigatório (instala serviço Windows, escreve em `Program Files`, registra firewall). |
| **Porta 3050/TCP** | Deve estar livre. Verifique: `netstat -an \| findstr 3050`. Se ocupada, identifique processo (`tasklist /fi "PID eq <PID>"`). |
| **Firewall / Antivírus** | Liberar porta 3050 TCP (entrada) para conexões remotas. Adicionar exceção para pasta do Firebird (`C:\Program Files\Firebird\Firebird_3_0` ou similar) no AV. |
| **Visual C++ Redistributable** | VC++ 2015–2022 (x86 e x64) — o instalador costuma incluir, mas mantenha atualizado. |
| **Espaço em disco** | Mínimo 500 MB em `C:\` (instalação + bases + logs + backups temporários). |
| **Remoção de versões antigas** | **Altamente recomendado** desinstalar Firebird/InterBase anteriores completamente antes de instalar nova versão (evita conflitos de `gds32.dll`, `fbclient.dll`, serviço, porta, registry). |

### Compatibilidade com BPA/SIA

| Sistema | Firebird mínimo | Firebird recomendado | Observações |
|---------|-----------------|----------------------|-------------|
| **BPA Magnético** | 2.5.x | 3.0.x (Superserver) | BPA é aplicação 32-bit Delphi; usa `fbclient.dll` 32-bit. Firebird 64-bit serve cliente 32-bit via WoW64. |
| **SIA/SUS** | 2.5.x | 3.0.x | Mesmo do BPA. |
| **Bases existentes** | — | — | **Firebird 3 NÃO abre bases criadas no Firebird 2.5 ou anterior.** Exige **backup no 2.5 (`gbak -b`) + restore no 3.0 (`gbak -c`)**. Planeje migração. |

### Janela de manutenção

- **Horário:** fora de expediente (bases paradas, nenhum usuário conectado).
- **Duração:** 15–30 min (instalação limpa) + tempo de backup/restore se migração de versão.
- **Comunicação:** avisar operadores BPA/SIA, equipe de faturamento, TI rede.

---

## Segurança e backup

### Checklist pré-instalação (obrigatório)

- [ ] **Ponto de restauração do Windows** criado (`SystemPropertiesProtection.exe` → Criar).
- [ ] **Backup de TODAS as bases de dados** (`.fdb` / `.gdb` / `.bdg`) via `gbak`:
  ```cmd
  REM Exemplo para cada base (ajuste caminhos, usuário, senha)
  gbak -b -v -user SYSDBA -pass masterkey localhost:C:\Dados\BPA\bpamag.bdg C:\Backup\bpamag_20261208.fbk
  gbak -b -v -user SYSDBA -pass masterkey localhost:C:\Dados\SIA\sia.fdb C:\Backup\sia_20261208.fbk
  ```
- [ ] **Backup da pasta de instalação atual do Firebird** (se houver): `C:\Program Files\Firebird\Firebird_<versão>` → `C:\Backup\Firebird_<versão>_<data>`.
- [ ] **Exportar configurações atuais** (`firebird.conf`, `databases.conf`, `aliases.conf` se existirem) → copiar para backup.
- [ ] **Anotar senha do SYSDBA** atual (padrão `masterkey` ou personalizada). Se desconhecida, veja "Recuperação de senha SYSDBA" na seção "Solução de problemas".
- [ ] **Confirmar SHA-256** do `setup_fire_windows_10.exe`.
- [ ] **Parar serviços dependentes** (BPA, SIA, aplicações que usam Firebird) → fechar todas as conexões.
- [ ] **Parar serviço Firebird atual** (se houver): `net stop "Firebird Guardian"` → `net stop "Firebird Server"` (ou nome do serviço personalizado).

> ⚠️ **NUNCA** instale/atualize Firebird com bases ativas ou usuários conectados. Risco de corrupção irreversível.

---

## Instalação limpa (passo a passo)

> Cenário: máquina **sem** Firebird anterior, ou após remoção completa de versão antiga.

### 1. Baixar e validar o instalador

```powershell
# Validar hash
Get-FileHash -Algorithm SHA256 "C:\Instaladores\Firebird\setup_fire_windows_10.exe"
# Esperado: 5D942F12CA5A9296A6C603498D79B0472F034CB90D3A32418CF4D7C2343A230D
```

> **Se o hash NÃO conferir:** não execute. Rebaixe da fonte oficial.

### 2. Executar como Administrador

Botão direito em `setup_fire_windows_10.exe` → **Executar como administrador**.

### 3. Assistente de instalação (telas típicas do instalador Firebird NSIS)

| Tela | Ação recomendada | Observação |
|------|------------------|------------|
| **Welcome / Boas-vindas** | Next / Avançar | — |
| **License Agreement** | "I accept the agreement" / "Aceito o contrato" | Licença IPL/IDPL |
| **Destination Folder** | Manter padrão: `C:\Program Files\Firebird\Firebird_3_0` (ou `Firebird_2_5`) | **Não use pasta com acentos/espaços**. Em Windows 64-bit, 32-bit vai para `Program Files (x86)` automaticamente. |
| **Select Components** | **Full / Completo** (Server + Client + Tools) | Para servidor BPA/SIA: **marque Server Components**. Para estação só cliente: desmarque Server, marque apenas Client. |
| **Server Mode** (se Firebird 3.0+) | **Superserver** (padrão/recomendado para BPA/SIA) | Superserver = 1 processo, cache compartilhado, SMP nativo no FB 3.0+. Classic/SuperClassic só se houver necessidade específica. |
| **Additional Tasks** | ✅ **Run as a Service** (Executar como serviço) — **OBRIGATÓRIO**<br>✅ **Start Firebird automatically** (Iniciar automaticamente)<br>✅ **Create Start Menu shortcuts**<br>☐ Use the Guardian (opcional; Windows já monitora serviços)<br>☐ Copy Firebird client library to `<system>` folder (deixe marcado para compatibilidade) | **Não marque "Run as Application"** exceto para testes isolados. |
| **SYSDBA Password** | **Defina senha forte** (ex.: `Zis4_viZuna83YoYo`) — **NÃO deixe `masterkey`** | Anote em local seguro (cofre de senhas). Se deixar vazio, alguns instaladores geram senha aleatória e salvam em `SYSDBA.password` na pasta de instalação. |
| **Install** | Install / Instalar | Aguarde conclusão. |
| **Finish** | ☐ "Start Firebird Server now" (já inicia como serviço) → Finish | Verifique serviço no passo 5. |

### 4. Pós-instalação imediata

1. **Verificar serviços** (`services.msc`):  
   - `Firebird Guardian` → Iniciado / Automático  
   - `Firebird Server` (`FirebirdServerDefaultInstance` ou similar) → Iniciado / Automático

2. **Testar conexão local** (abra `cmd` como Administrador):
   ```cmd
   cd "C:\Program Files\Firebird\Firebird_3_0\bin"  (ou pasta de instalação)
   isql -user SYSDBA -pass 'SUA_SENHA' -z
   ```
   Deve mostrar versão do Firebird, arquitetura, protocolo XNET/TCP, e conectar sem erros.

3. **Testar porta 3050**:
   ```cmd
   netstat -an | findstr 3050
   # Deve mostrar: TCP 0.0.0.0:3050 0.0.0.0:0 LISTENING
   telnet localhost 3050  (deve conectar e mostrar banner Firebird)
   ```

4. **Alterar senha SYSDBA se usou `masterkey`** (obrigatório em rede):
   ```sql
   -- No isql conectado:
   ALTER USER SYSDBA SET PASSWORD 'NovaSenhaForte123!';
   ```

5. **Configurar `firebird.conf`** (pasta de instalação) — ajustes recomendados para BPA/SIA:
   ```ini
   # Descomente e ajuste:
   DefaultDbCachePages = 8192        # 8k páginas ≈ 64 MB cache (ajuste p/ RAM disponível)
   MaxUnflushedWrites = 100
   ForcedWrites = 1                  # SEMPRE 1 (segurança) — nunca 0 em produção
   RemoteBindAddress = 0.0.0.0       # Aceita conexões remotas (se servidor de rede)
   WireCrypt = Enabled               # Criptografia de rede (Firebird 3+)
   AuthServer = Srp, Win_Sspi        # Autenticação segura + Windows SSPI
   ```
   Após alterar: reiniciar serviço (`net stop "Firebird Server" && net start "Firebird Server"`).

6. **Firewall do Windows** — criar regra de entrada TCP 3050 (se servidor de rede):
   ```powershell
   New-NetFirewallRule -DisplayName "Firebird 3050 TCP" -Direction Inbound -Protocol TCP -LocalPort 3050 -Action Allow -Profile Domain,Private
   ```

### 5. Criar base de dados do BPA/SIA (se instalação limpa total)

- **Pelo BPA:** siga Manual 01 (primeira execução → "Novo" → define pasta da base).
- **Pelo SIA:** conforme manual do SIA.
- **Manualmente (isql):**
  ```sql
  CREATE DATABASE 'C:\DATASUS\BPA\bpamag.fdb' USER 'SYSDBA' PASSWORD 'sua_senha' PAGE_SIZE 8192 DEFAULT CHARACTER SET WIN1252;
  ```

---

## Atualização de versão existente (preservando bases)

> Cenário: Firebird 2.5 → 3.0, ou 3.0.x → 3.0.y (patch), ou 3.0 → 4.0/5.0.

### Atualização de patch (mesma versão maior, ex.: 3.0.12 → 3.0.14)

1. **Backup completo** de todas as bases (`.fbk` via `gbak -b`).
2. **Backup da pasta de instalação** (`C:\Program Files\Firebird\Firebird_3_0`).
3. **Parar serviços**: `net stop "Firebird Guardian" && net stop "Firebird Server"`.
4. **Executar novo instalador** como Administrador → **mesma pasta de destino** → componentes iguais → **senha SYSDBA igual** (ou o instalador detecta e preserva).
5. **Verificar `firebird.conf` / `databases.conf`** — o instalador pode sobrescrever; reaplique ajustes personalizados do backup.
6. **Iniciar serviços** → testar `isql -z` → testar conexão BPA/SIA.

### Migração de versão maior (ex.: 2.5 → 3.0, 3.0 → 4.0/5.0) — **EXIGE BACKUP/RESTORE**

> ⚠️ **Firebird NÃO abre bases de versões anteriores.** O formato de página (ODS) muda. **Obrigatório:** backup no antigo + restore no novo.

**Procedimento padrão (2.5 → 3.0):**

1. **No Firebird 2.5 (antigo):**
   ```cmd
   # Para cada base:
   gbak -b -v -user SYSDBA -pass masterkey localhost:C:\Dados\BPA\bpamag.fdb C:\Backup\bpamag_fb25_20261208.fbk
   gbak -b -v -user SYSDBA -pass masterkey localhost:C:\Dados\SIA\sia.fdb C:\Backup\sia_fb25_20261208.fbk
   # Backup do security2.fdb (usuários):
   gbak -b -v -user SYSDBA -pass masterkey localhost:C:\Program Files\Firebird\Firebird_2_5\security2.fdb C:\Backup\security2_fb25_20261208.fbk
   ```

2. **Desinstalar Firebird 2.5** (Painel de Controle → Programas → Firebird 2.5 → Desinstalar).  
   **Ou** instalar 3.0 em pasta diferente + porta diferente (múltiplos servidores — avançado).

3. **Instalar Firebird 3.0** (passos da "Instalação limpa" acima).

4. **No Firebird 3.0 (novo):**
   ```cmd
   # Restaurar bases (cria novo arquivo .fdb com ODS 12.x):
   gbak -c -v -user SYSDBA -pass 'nova_senha' C:\Backup\bpamag_fb25_20261208.fbk localhost:C:\Dados\BPA\bpamag.fdb
   gbak -c -v -user SYSDBA -pass 'nova_senha' C:\Backup\sia_fb25_20261208.fbk localhost:C:\Dados\SIA\sia.fdb
   
   # Atualizar security database (usuários/permissões):
   # Firebird 3 usa security3.fdb. Script oficial:
   isql -user SYSDBA -pass 'nova_senha' -i "C:\Program Files\Firebird\Firebird_3_0\misc\upgrade\security\security_database.sql" localhost:security3.fdb
   # Ou recriar usuários manualmente via CREATE/ALTER USER.
   ```

5. **Testar BPA/SIA** → ajustar `databases.conf` (aliases) se caminhos mudaram.

6. **Atualizar string de conexão nas estações cliente** (se IP/porta/alias mudaram).

### Migração 3.0 → 4.0 / 5.0

- Mesmo procedimento: **backup no 3.0 (`gbak -b`) → restore no 4.0/5.0 (`gbak -c`)**.
- Verifique *Release Notes* da versão alvo para *Compatibility Issues* (ex.: mudanças em `RDB$ADMIN`, plugins de autenticação, `firebird.conf` parameters).
- Firebird 4.0/5.0: ODS 13/14 — **incompatível com ODS 12 (FB 3.0)**.

---

## Validação pós-instalação

| # | Verificação | Como testar | Critério de aceite |
|---|-------------|-------------|---------------------|
| 1 | Serviços rodando | `services.msc` → Firebird Guardian / Server = "Em execução", Tipo "Automático" | Sim |
| 2 | Porta 3050 ouvindo | `netstat -an \| findstr 3050` | `TCP 0.0.0.0:3050 LISTENING` |
| 3 | `isql -z` conecta local | `isql -user SYSDBA -pass 'senha' -z` | Mostra versão, ODS, arquitetura, protocolo |
| 4 | Conexão remota (se servidor) | De estação cliente: `isql -user SYSDBA -pass 'senha' servidor/3050:alias` | Conecta sem erro |
| 5 | BPA abre e conecta | Abrir BPA → login → tela principal | Sem "Erro de conexão" |
| 6 | SIA abre e conecta (se aplicável) | Abrir SIA → processar remessa teste | Sem erro de banco |
| 7 | `gbak` backup/restore teste | `gbak -b ...` → `gbak -c ...` em base teste | Completa sem erros |
| 8 | `nbackup` (incremental) teste | `nbackup -L -U SYSDBA -P senha alias` → `nbackup -N` | Trava/libera base OK |
| 9 | Log do Firebird limpo | `type "C:\Program Files\Firebird\Firebird_3_0\firebird.log"` | Sem erros recorrentes (ex.: "lock manager", "page checksum") |
| 10 | Configurações aplicadas | `type firebird.conf \| findstr "DefaultDbCachePages\|ForcedWrites\|WireCrypt"` | Valores esperados |

> ✅ **Assinatura de validação:** Técnico responsável ___________________ Data ____/____/_______

---

## Como reverter (rollback)

| Cenário | Procedimento |
|---------|--------------|
| **Falha na instalação / serviços não sobem** | 1. Desinstalar Firebird novo (Painel de Controle). 2. Restaurar pasta de instalação anterior do backup (`C:\Backup\Firebird_<versão>_<data>` → `C:\Program Files\Firebird\...`). 3. Recriar serviço (se necessário): `instsvc.exe install -auto -name FirebirdServerDefaultInstance` (ver `README.instsvc.txt`). 4. Iniciar serviços → testar. |
| **Migração 2.5→3.0 falhou / base corrompida no restore** | 1. Manter Firebird 3.0 instalado. 2. Apagar base `.fdb` criada com falha. 3. Refazer `gbak -c` a partir do `.fbk` do 2.5 (backup íntegro). 4. Se `.fbk` também corrompido → restaurar cópia física da base `.fdb` do 2.5 (backup de arquivo frio: serviço parado + cópia do arquivo). 5. Se nada funcionar → acionar suporte especializado Firebird/DATASUS. |
| **Atualização de patch quebrou compatibilidade (raro)** | 1. Desinstalar patch. 2. Reinstalar versão anterior (instalador salvo). 3. Restaurar `firebird.conf`/`databases.conf` do backup. 4. Bases `.fdb` **não são alteradas** por patch de engine — devem abrir normal. |
| **Senha SYSDBA perdida após instalação** | Ver "Recuperação de senha SYSDBA" em "Solução de problemas". |

> ⚠️ **Rollback de versão maior (3.0 → 2.5) NÃO é suportado nativamente.** Bases ODS 12 não abrem no 2.5. Só restaure backup `.fbk` feito no 2.5 *antes* da migração.

---

## Solução de problemas (tabela sintoma/causa/ação)

| Sintoma | Causa provável | Ação recomendada |
|---------|----------------|------------------|
| Instalador não abre / "Não é um aplicativo Win32 válido" | Download corrompido / arquitetura errada / AV bloqueou | 1. Rebaixar + conferir SHA-256. 2. Verificar se é 32-bit (roda em WoW64). 3. Desativar AV temporário. |
| "Access denied" / instalação falha no meio | Sem permissão de Administrador / pasta destino protegida / arquivo em uso | 1. Executar como Administrador. 2. Parar serviços Firebird antes. 3. Fechar AV/EDR. 4. Verificar permissões NTFS em `C:\Program Files\Firebird`. |
| Serviço Firebird não inicia / "Error 1053" / "The service did not respond" | Porta 3050 ocupada / `firebird.conf` inválido / DLLs faltando / permissão pasta | 1. `netstat -an \| findstr 3050` → matar processo ou mudar porta em `firebird.conf` (`RemoteServicePort`). 2. Ver `firebird.log` (pasta instalação). 3. `sfc /scannow` + reinstalar VC++ Redist. 4. Verificar se conta do serviço (LocalSystem ou usuário dedicado) tem acesso à pasta. |
| BPA/SIA: "Erro de conexão com o banco de dados" | Firebird parado / porta errada / `firebird.conf` não aceita remoto / firewall / caminho base errado | 1. `services.msc` → Firebird rodando? 2. `telnet servidor 3050`. 3. `firebird.conf`: `RemoteBindAddress = 0.0.0.0`, `RemoteServicePort = 3050`. 4. Firewall: regra entrada 3050 TCP. 5. No BPA: caminho da base correto (UNC se rede). |
| "Unavailable database" / "Unable to complete network request to host" | Protocolo de conexão / string de conexão errada / IPv6 vs IPv4 | 1. Use `localhost:alias` (XNET local) ou `servidor:3050:alias` (TCP). 2. No BPA/SIA, configure alias em `databases.conf` no servidor. 3. Teste `isql -user SYSDBA -pass senha servidor:alias`. |
| "Your user name and password are not defined" | Usuário não existe no security database / senha errada / plugin de auth mismatch | 1. Conectar local como SYSDBA → `CREATE USER ...` ou `ALTER USER ...`. 2. Verificar `AuthServer` em `firebird.conf` (Srp, Win_Sspi). 3. Se legado: `WireCrypt = Disabled`, `UserManager = Legacy_UserManager` (não recomendado). |
| "Database file appears corrupt" / "Checksum error on page" | Corrupção física (disco, queda de energia, ForcedWrites=0, kill -9) | 1. `gfix -v -full -user SYSDBA -pass senha alias` (valida). 2. `gfix -mend -user SYSDBA -pass senha alias` (tenta reparar — **pode perder dados**). 3. **Melhor:** restore do último backup `.fbk` válido (`gbak -c`). 4. Verificar hardware (SMART, RAM, controladora RAID). |
| Backup `gbak` falha com "I/O error" / "lock conflict" | Base corrompida / usuários conectados / disco cheio / permissão | 1. `gfix -shut -force 0 alias` (desliga base) → backup → `gfix -online alias`. 2. Verificar espaço em disco. 3. `gbak -g` (garbage collect) antes do backup. |
| Lentidão extrema / CPU 100% no `firebird.exe` | Consulta mal otimizada / índices faltando / cache pequeno / `ForcedWrites=0` perigoso / estatísticas desatualizadas | 1. `gstat -h alias` → ver ODS, sweep interval. 2. `SET STATISTICS ON` no isql → analisar planos. 3. Ajustar `DefaultDbCachePages`. 4. `gfix -housekeeping 0` (desliga sweep automático) + agendar sweep noturno. 5. `ForcedWrites = 1` **sempre**. |
| Erro "Multiple Firebird instances using same port" | Duas instalações (ex.: 2.5 e 3.0) rodando juntas na porta 3050 | 1. Parar uma (desinstalar ou mudar porta no `firebird.conf` → `RemoteServicePort = 3051`). 2. Atualizar clientes para nova porta. |
| Cliente 32-bit não conecta no Firebird 64-bit | `fbclient.dll` 32-bit não encontrado / WoW64 redirecionamento | 1. Instalador 64-bit coloca `fbclient.dll` 32-bit em `$(install)\WOW64` + copia para `C:\Windows\SysWOW64` (se marcado). 2. Verificar se `C:\Windows\SysWOW64\fbclient.dll` existe e é 32-bit. 3. Ou instalar Firebird 32-bit no servidor (roda em WoW64). |

### Recuperação de senha SYSDBA (Firebird 3.0+)

1. Parar serviço: `net stop "Firebird Server"`.
2. Editar `firebird.conf` → adicionar temporariamente: `AuthServer = Legacy_Auth` e `UserManager = Legacy_UserManager` e `WireCrypt = Disabled`.
3. Iniciar serviço: `net start "Firebird Server"`.
4. Conectar com `gsec` (legado) ou `isql` com senha `masterkey` (padrão legado):
   ```cmd
   gsec -user SYSDBA -pass masterkey -modify SYSDBA -pw NovaSenhaForte123!
   ```
5. Parar serviço → restaurar `firebird.conf` original (Srp, Win_Sspi, WireCrypt=Enabled) → iniciar serviço.
6. Testar com nova senha.

> **Firebird 3.0+ com Srp:** se não funcionou, use o arquivo `SYSDBA.password` gerado na instalação (pasta de instalação) ou reinstale definindo senha conhecida.

---

## Boas práticas e recomendações

| Área | Recomendação |
|------|--------------|
| **Arquitetura** | Use Firebird **64-bit** no servidor (melhor uso de RAM > 4 GB). Cliente BPA 32-bit conecta via `fbclient.dll` 32-bit (WoW64). |
| **Modo Servidor** | **Superserver** para BPA/SIA (cache compartilhado, SMP nativo no FB 3.0+). Classic só se houver muitas bases isoladas ou necessidade de processos separados. |
| **Cache de páginas** | `DefaultDbCachePages = 8192` (64 MB) a `32768` (256 MB) conforme RAM. Não ultrapasse 50% da RAM livre. |
| **ForcedWrites** | **SEMPRE = 1 (On)**. `0` (Off) só em base *read-only* ou teste. Risco de corrupção silenciosa em queda de energia. |
| **Sweep / Housekeeping** | Intervalo padrão 20.000. Para bases grandes: aumente para 100.000 + agende `gfix -sweep` noturno via Task Scheduler. |
| **Backups** | **Diário** via `gbak -b -g -v` (garbage collect + verbose). Guarde **3 gerações** (pai/filho/neto) + mensal fora do site. Teste restore **mensalmente**. |
| **Backup incremental** | `nbackup` (Firebird 2.5+) para bases grandes — bloqueia gravação por segundos, copia páginas alteradas. Requer planejamento. |
| **Monitoramento** | `fbmgr` / `fbmon` / scripts `isql` consultando `MON$` tables. Alertas: conexões > 80% do max, sweep rodando em horário comercial, disco > 80%, `firebird.log` erros. |
| **Segurança** | - Senha SYSDBA forte + cofre.<br>- `WireCrypt = Enabled` (FB 3+).<br>- `AuthServer = Srp, Win_Sspi`.<br>- `DatabaseAccess = Restrict` (lista pastas permitidas em `databases.conf`).<br>- Desabilitar `Engine12` (embedded) se não usado: `Providers = Remote,Loopback`.<br>- Firewall: só porta 3050 entrada, só IPs autorizados. |
| **Atualizações** | Acompanhe <https://firebirdsql.org/en/release-notes/>. Aplique patches de segurança (ex.: 3.0.14 → 3.0.15). Teste em homologação antes de produção. |
| **Documentação** | Mantenha inventário: versão FB, ODS, caminho instalação, pasta bases, aliases (`databases.conf`), senhas (cofre), backups (local, frequência, última validação), responsáveis. |

---

## Checklist final

### Instalação limpa
- [ ] Hash SHA-256 conferido
- [ ] Executado como Administrador
- [ ] Pasta destino padrão (sem acentos/espaços)
- [ ] Componentes: Server + Client + Tools
- [ ] Modo: Superserver
- [ ] Serviço: Automático + Guardian (opcional)
- [ ] Senha SYSDBA forte definida (≠ `masterkey`)
- [ ] Serviços rodando (`services.msc`)
- [ ] Porta 3050 ouvindo (`netstat`)
- [ ] `isql -z` conecta e mostra versão correta
- [ ] `firebird.conf` ajustado (cache, ForcedWrites=1, WireCrypt, RemoteBindAddress)
- [ ] Firewall regra entrada 3050 TCP (se servidor rede)
- [ ] Teste conexão remota (estação cliente)
- [ ] BPA/SIA conectam e operam
- [ ] Backup teste `gbak` OK
- [ ] Documentação/inventário atualizado

### Atualização / Migração
- [ ] Backup **todas** bases (`.fbk` válidos testados)
- [ ] Backup pasta instalação + configs
- [ ] Serviços parados
- [ ] Versão antiga removida (migração maior) ou instalador novo na mesma pasta (patch)
- [ ] Senha SYSDBA preservada/redefinida
- [ ] Configs (`firebird.conf`, `databases.conf`) reaplicadas
- [ ] Serviços rodando
- [ ] `isql -z` versão nova
- [ ] Restore das bases (migração maior) / bases abrem normal (patch)
- [ ] Security database atualizada (migração maior)
- [ ] BPA/SIA conectam, digitam, exportam
- [ ] Backup pós-atualização gerado

---

## Suporte

| Canal | Detalhes |
|-------|----------|
| **Firebird Official Documentation** | <https://firebirdsql.org/en/documentation/> — Quick Start Guide 3.0, Release Notes, Reference Manuals |
| **Firebird 3 Quick Start Guide (HTML)** | <https://firebirdsql.org/manual/qsg3.html> — instalação, configuração, segurança, backup |
| **Firebird Release Notes** | <https://firebirdsql.org/en/release-notes/> — *Compatibility Issues*, *Installation Notes*, *New Features* por versão |
| **Firebird Downloads (oficiais)** | <https://firebirdsql.org/en/server-packages/> • GitHub Releases: <https://github.com/FirebirdSQL/firebird/releases> |
| **DATASUS Manual Firebird Win7 (PDF legado)** | `ftp://arpoador.datasus.gov.br/siasus/Documentos/Manual_Instalacao_FIREBIRD_Win7.pdf` |
| **Listas de discussão / Suporte comunitário** | <https://firebirdsql.org/en/support/> — firebird-support@yahoogroups.com, firebird-devel, StackOverflow tag `firebird` |
| **IBPhoenix (comercial/consultoria)** | <https://www.ibphoenix.com/> — ferramentas, livros, suporte pago |
| **Suporte SEMUSA (interno)** | Ramal / e-mail / sistema de chamados — **registre número do chamado** |

> **Antes de abrir chamado:** tenha — versão Firebird (`isql -z`), ODS da base (`gstat -h`), SO/arquitetura, `firebird.conf` relevante, `firebird.log` (últimas 100 linhas), print do erro, backup disponível (sim/não), hash do instalador usado.

---

## Histórico de versões deste manual

| Versão | Data | Autor | Alteração |
|--------|------|-------|-----------|
| 1.0 | 08/12/2026 | SEMUSA — Suporte BPA | Criação inicial baseada em Firebird 3 Quick Start Guide oficial, Release Notes, manual DATASUS legado e boas práticas de produção. |