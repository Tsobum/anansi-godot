# Layer 52 of the shared sheet: the pirates' airship. The page is cut out of the owner's own picture and flattened
# (source/airship.png); this only puts it in the sheet.   python3 tools/make_airship_layer.py
from PIL import Image
import guild_ink as ink
ink.page = Image.open(ink.HERE + '/../source/airship.png').convert('RGBA'); ink.finish(10, 2)
