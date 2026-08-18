# 🎮 Discord Game Badge Farm (Variedade de Jogos)

Script em PowerShell para automatizar o desbloqueio da insígnia **"Variedade de Jogos" (Game Variety)** no Discord Desktop, simulando jogos detectáveis oficiais com interface gráfica Win32 nativa e suporte a modo turbo em lotes paralelos.

---

## 📸 Prova de Funcionamento

![Insígnia Desbloqueada - Universalista](https://raw.githubusercontent.com/kronosdophp/DiscordInsignaGame/main/proof.png)

> **Insígnia alcançada**: *Variedade de jogos - UNIVERSALISTA (146+ jogos detectados)*

---

## ⚡ Funcionalidades

- **260+ Jogos 100% Oficiais**: Base extraída diretamente da API de aplicações detectáveis do Discord.
- **Estrutura de Pastas e Subpastas Reais**: Cria as árvores exatas exigidas pelo detector do Discord (ex: `win64\cs2.exe`, `bin\x64\cyberpunk2077.exe`, `game\eldenring.exe`).
- **Modo Turbo em Lotes**: Executa até 4 jogos em paralelo por 10 segundos, permitindo bater mais de 100 jogos em menos de 5 minutos.
- **Encerramento Seguro**: Evita conflitos de processos e limpa todos os arquivos temporários automaticamente.

---

## 🚀 Como Usar

### 1. Pré-requisitos
1. Abra o **Discord Desktop** no Windows.
2. Vá em **Configurações de Usuário > Privacidade da Atividade**.
3. Ative a opção: **"Compartilhar seu status de atividade com outras pessoas"** (ou *"Exibir atividade atual como mensagem de status"*).

### 2. Executar o Script

Abra o PowerShell na pasta do projeto e execute:

```powershell
powershell -ExecutionPolicy Bypass -File .\jogo.ps1
```

1. Escolha a quantidade de jogos desejada (padrão: 140 novos jogos ou todos os 260).
2. Escolha o modo de velocidade (padrão: Modo Turbo).
3. Ao finalizar, vá ao Discord e aperte `Ctrl + R` para recarregar o cliente e visualizar suas novas insígnias no perfil!
