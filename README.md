Scripts de Limpeza e Otimização do Windows

Coleção organizada de scripts para manter o Windows rápido e com espaço livre, com tudo acessível por um único Menu.bat.

O que tem

Agente de lentidão: roda em segundo plano (tarefa agendada no logon). Quando a média de 1 minuto passa de 85% de CPU, 88% de RAM ou 95% de disco, ou quando o C: tem menos de 10% livre, ele otimiza (libera memória de processos ociosos, baixa a prioridade dos que mais usam CPU, limpa o DNS) e faz limpeza segura (temporários antigos, caches de navegadores e apps fechados, relatórios de erro).
Otimização: memória, sistema, TRIM do SSD e rede.
Limpeza segura: temporários, caches, fila de impressão e Windows Update.
Manutenção: SFC/DISM, CHKDSK sem reinício, reparo do Windows Update, relatório de espaço e programas de inicialização.
Limpeza definitiva: logs de eventos, Windows.old, Prefetch e Panther, isolada em pasta própria, com confirmação no menu. O agente nunca usa essa pasta.
Requisitos: Windows 10/11 e PowerShell 5.1 ou superior. A maioria dos scripts exige administrador, e o Menu.bat já pede a elevação.

Aviso: leia os scripts antes de rodar. Os de limpeza-definitiva/ não podem ser desfeitos.
