# Xournal++ Config (Samsung Tab S10 Dark + FitWidthCenter)

Configuração personalizada do **Xournal++** (v1.3+) com:
- **Plugin `FitWidthCenter`:** substitui o botão `Zoom Fit` na barra inferior para **centralizar a página horizontalmente** e **ajustar o zoom proporcionalmente à largura do monitor/janela atual** (adapta automaticamente em qualquer PC, resolução, escala DPI ou janela dividida). Atalho opcional: `Ctrl+Shift+0`.
- **Toolbar `Samsung Tab S10`:** barra superior limpa + rodapé minimalista.
- **Paleta `Samsung Tab S10 Dark`:** cores calibradas para fundo escuro pontilhado.
- **`settings.xml`:** estabilizador de traço, papel pontilhado escuro, rolagem ilimitada e ajustes de caneta/mesa digitalizadora.

## Como instalar em outro PC (Windows)

Feche o Xournal++ e rode no PowerShell:

```powershell
git clone https://github.com/pxdrz979/xournalpp-config.git
cd xournalpp-config
.\install.ps1
```

O script cria backup automático da configuração anterior e ajusta os caminhos para o usuário atual do Windows.

## Linux

```bash
git clone https://github.com/pxdrz979/xournalpp-config.git
cd xournalpp-config
chmod +x install.sh && ./install.sh
```
