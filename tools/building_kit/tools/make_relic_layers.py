# Layers 47 and 48 of the shared sheet: the reliquary line. The pages are the owner's own pictures, cut out and flattened
# (source/reliquary_a.png, source/reliquary_b.png); this only puts them in the sheet.   python3 tools/make_relic_layers.py
from PIL import Image
import guild_ink as ink
for col, name in ((2, 'a'), (3, 'b')):
    ink.page = Image.open('%s/../source/reliquary_%s.png' % (ink.HERE, name)).convert('RGBA'); ink.finish(9, col)
