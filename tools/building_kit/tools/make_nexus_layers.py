# Layer 50 of the shared sheet: the elemental nexus line. The page is cut out of the owner's own pictures and flattened
# (source/elemental_nexus.png); this only puts it in the sheet.   python3 tools/make_nexus_layers.py
from PIL import Image
import guild_ink as ink
ink.page = Image.open(ink.HERE + '/../source/elemental_nexus.png').convert('RGBA'); ink.finish(10, 0)
