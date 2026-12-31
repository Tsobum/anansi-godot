# Layer 49 of the shared sheet: the prism array line. The page is cut out of the owner's own pictures and flattened
# (source/prism_array.png); this only puts it in the sheet.   python3 tools/make_star_layers.py
from PIL import Image
import guild_ink as ink
ink.page = Image.open(ink.HERE + '/../source/prism_array.png').convert('RGBA'); ink.finish(9, 4)
