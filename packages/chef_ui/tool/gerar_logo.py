"""Gera as imagens do chapéu (assets do chef_ui) e as fontes dos ícones dos apps.

Uso (precisa do Pillow):  python3 tool/gerar_logo.py <logo.png> <raiz do repositório>
Depois, em cada app:      dart run flutter_launcher_icons
"""
import sys
from PIL import Image

origem, raiz = sys.argv[1], sys.argv[2]
VERMELHO = (0xED, 0x21, 0x2A)
VINHO = (0x5D, 0x15, 0x15)

logo = Image.open(origem).convert('RGBA')
# Só o chapéu (o texto "Chef" começa em y≈3930 no original).
chapeu = logo.crop((2300, 60, 6200, 3700))
chapeu = chapeu.crop(chapeu.getchannel('A').getbbox())
alpha = chapeu.getchannel('A')

def colorido(cor):
    im = Image.new('RGBA', chapeu.size, cor + (0,))
    im.putalpha(alpha)
    return im

def reduzir(im, altura):
    return im.resize((round(im.width * altura / im.height), altura), Image.LANCZOS)

# Assets do app (altura 288 px: nítido até 3x num ícone de 96 dp).
for nome, cor in [('chapeu.png', VERMELHO), ('chapeu_branco.png', (255, 255, 255))]:
    reduzir(colorido(cor), 288).save(f'{raiz}/packages/chef_ui/assets/{nome}', optimize=True)

def icone(fundo, cor, escala, transparente=False):
    """Quadrado 1024 com o chapéu centralizado ocupando `escala` da largura."""
    lado = 1024
    tela = Image.new('RGBA', (lado, lado), (0, 0, 0, 0) if transparente else fundo + (255,))
    ch = colorido(cor)
    larg = round(lado * escala)
    ch = ch.resize((larg, round(ch.height * larg / ch.width)), Image.LANCZOS)
    tela.alpha_composite(ch, ((lado - ch.width) // 2, (lado - ch.height) // 2))
    return tela

for app, fundo, cor in [('cliente', (255, 255, 255), VERMELHO), ('cozinha', VINHO, (255, 255, 255))]:
    pasta = f'{raiz}/apps/{app}/icone'
    # Ícone clássico (Android < 8): quadrado cheio.
    icone(fundo, cor, 0.72).save(f'{pasta}/icone.png', optimize=True)
    # Ícone adaptativo (Android 8+): só o desenho. O flutter_launcher_icons já aplica
    # 16% de margem, então o chapéu ocupa quase todo o quadrado aqui.
    icone(fundo, cor, 0.70, transparente=True).save(f'{pasta}/icone_frente.png', optimize=True)
print('ok', chapeu.size)
