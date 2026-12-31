# Layer 51 of the shared sheet: the assassins' line. The page is cut out of the owner's own pictures and flattened
# (source/continental.png); this only puts it in the sheet.   python3 tools/make_contract_layers.py
from PIL import Image
import guild_ink as ink
ink.page = Image.open(ink.HERE + '/../source/continental.png').convert('RGBA'); ink.finish(10, 1)
