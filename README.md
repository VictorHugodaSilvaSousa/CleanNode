# Scripts de limpeza e otimização do Windows

Coleção de scripts `.bat`/PowerShell para Windows 10/11 (testado em PT-BR). Execute `Menu.bat`: ele pede administrador e lista tudo por categoria.

## Estrutura

| Pasta | Conteúdo |
|---|---|
| `agente/` | Agente que monitora CPU/RAM/disco e age sozinho quando o PC fica lento |
| `otimizar/` | Memória, sistema, SSD (TRIM) e rede |
| `limpeza/` | Limpeza segura: temporários, caches, spooler, Windows Update |
| `manutencao/` | SFC/DISM, CHKDSK, reparo do Windows Update, relatórios, telemetria |
| `limpeza-definitiva/` | **Irreversível**: logs de eventos, Windows.old, Prefetch, Panther |

## Agente de lentidão

`agente\Agente_Lentidao.bat` → opção 1 instala uma tarefa agendada que inicia a cada logon.

- **Detecta lentidão:** média de 1 min acima de 85% CPU, 88% RAM ou 95% disco; ou menos de 10% livre no C:.
- **Otimiza:** libera memória de processos ociosos, baixa a prioridade dos que mais usam CPU, limpa DNS.
- **Limpa (só o seguro):** temporários com mais de 1 dia, caches de navegadores/apps fechados, relatórios WER.
- **Nunca** executa nada de `limpeza-definitiva/`.
- Limites e intervalos ficam no topo de `Agente_Lentidao.ps1`. Log: `%ProgramData%\AgenteLentidao\agente.log`.
- Ao instalar, o script é copiado para `%ProgramData%\AgenteLentidao` (somente leitura para usuários comuns), já que a tarefa roda com privilégios de administrador.
- Remover: opção 2 do mesmo menu.

## Aviso

Use por sua conta e risco. Scripts exigem administrador e alteram o sistema; leia antes de rodar. Os de `limpeza-definitiva/` não podem ser desfeitos.
