class_name ProceduralSprites
extends RefCounted

## Generates crisp geometric fallback ImageTextures for early development.
## Swap real art into each Sprite2D.texture later without changing gameplay logic.


static func create_player_texture() -> ImageTexture:
	var img: Image = Image.create(28, 48, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))

	# Charcoal cloak body
	img.fill_rect(Rect2i(2, 16, 24, 32), Color(0.165, 0.157, 0.18, 1.0))
	img.fill_rect(Rect2i(0, 18, 28, 26), Color(0.14, 0.132, 0.155, 1.0))
	# Ash mantle / shoulders & hood
	img.fill_rect(Rect2i(0, 0, 28, 18), Color(0.24, 0.228, 0.265, 1.0))
	img.fill_rect(Rect2i(2, 0, 24, 16), Color(0.285, 0.27, 0.312, 1.0))
	# Subtle bottom cloak tatters
	img.fill_rect(Rect2i(2, 44, 6, 4), Color(0.0, 0.0, 0.0, 0.0))
	img.fill_rect(Rect2i(19, 45, 7, 3), Color(0.0, 0.0, 0.0, 0.0))
	# Glowing ember-orange visor facing RIGHT (flip_h = true mirrors LEFT)
	img.fill_rect(Rect2i(16, 7, 11, 7), Color(1.0, 0.416, 0.102, 1.0))
	img.fill_rect(Rect2i(20, 9, 6, 3), Color(1.0, 0.82, 0.48, 1.0))

	return ImageTexture.create_from_image(img)


static func create_slash_texture() -> ImageTexture:
	var w: int = 84
	var h: int = 56
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))

	var center_y: float = float(h) * 0.5
	for x: int in range(w):
		for y: int in range(h):
			var nx: float = float(x) / float(w)
			var dy: float = (float(y) - center_y) / (float(h) * 0.5)
			var outer_x: float = 0.96 - dy * dy * 0.72
			var inner_x: float = 0.54 - dy * dy * 0.48
			if nx >= inner_x and nx <= outer_x and absf(dy) <= 0.94:
				var band: float = (nx - inner_x) / maxf(0.01, outer_x - inner_x)
				var col: Color
				if band > 0.52 and absf(dy) < 0.74:
					col = Color(1.0, 0.92, 0.7, 0.98)
				else:
					col = Color(1.0, 0.44, 0.11, 0.92)
				img.set_pixel(x, y, col)

	return ImageTexture.create_from_image(img)


static func create_ash_walker_texture() -> ImageTexture:
	var img: Image = Image.create(38, 44, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))

	# Heavy charcoal legs & torso
	img.fill_rect(Rect2i(4, 14, 30, 30), Color(0.145, 0.135, 0.158, 1.0))
	img.fill_rect(Rect2i(14, 36, 8, 8), Color(0.0, 0.0, 0.0, 0.0))
	# Dark-stone shoulder armor
	img.fill_rect(Rect2i(0, 4, 38, 14), Color(0.245, 0.23, 0.265, 1.0))
	img.fill_rect(Rect2i(5, 0, 28, 6), Color(0.29, 0.275, 0.315, 1.0))
	# Glowing red-orange eyes facing RIGHT
	img.fill_rect(Rect2i(22, 8, 5, 5), Color(1.0, 0.28, 0.08, 1.0))
	img.fill_rect(Rect2i(30, 8, 5, 5), Color(1.0, 0.48, 0.14, 1.0))

	return ImageTexture.create_from_image(img)


static func create_cinder_wisp_texture() -> ImageTexture:
	var size: int = 44
	var img: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))

	var c: float = float(size) * 0.5
	for x: int in range(size):
		for y: int in range(size):
			var d: float = absf(float(x) - c) + absf(float(y) - c)
			if d <= 8.0:
				img.set_pixel(x, y, Color(1.0, 0.92, 0.62, 1.0))
			elif d <= 16.0:
				img.set_pixel(x, y, Color(1.0, 0.42, 0.1, 0.96))
			elif d <= 21.0:
				img.set_pixel(x, y, Color(0.22, 0.14, 0.16, 0.94))

	return ImageTexture.create_from_image(img)


static func create_cinder_warden_texture() -> ImageTexture:
	var w: int = 76
	var h: int = 132
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))

	# Obsidian armored legs & cape base
	img.fill_rect(Rect2i(10, 42, 56, 90), Color(0.125, 0.112, 0.138, 1.0))
	img.fill_rect(Rect2i(14, 40, 48, 88), Color(0.16, 0.148, 0.176, 1.0))
	# Pauldrons
	img.fill_rect(Rect2i(0, 40, 20, 28), Color(0.245, 0.23, 0.265, 1.0))
	img.fill_rect(Rect2i(56, 40, 20, 28), Color(0.245, 0.23, 0.265, 1.0))
	# Crowned citadel helm
	img.fill_rect(Rect2i(20, 14, 36, 28), Color(0.2, 0.185, 0.218, 1.0))
	img.fill_rect(Rect2i(16, 4, 10, 16), Color(0.22, 0.2, 0.24, 1.0))
	img.fill_rect(Rect2i(34, 0, 8, 18), Color(0.26, 0.235, 0.275, 1.0))
	img.fill_rect(Rect2i(50, 4, 10, 16), Color(0.22, 0.2, 0.24, 1.0))
	# Glowing visor facing RIGHT
	img.fill_rect(Rect2i(40, 24, 16, 8), Color(1.0, 0.38, 0.08, 1.0))
	img.fill_rect(Rect2i(46, 26, 8, 4), Color(1.0, 0.86, 0.5, 1.0))
	# Glowing ember chest core
	img.fill_rect(Rect2i(28, 60, 20, 28), Color(1.0, 0.42, 0.1, 1.0))
	img.fill_rect(Rect2i(33, 66, 10, 16), Color(1.0, 0.88, 0.54, 1.0))

	return ImageTexture.create_from_image(img)


static func create_warden_sword_texture() -> ImageTexture:
	var w: int = 32
	var h: int = 128
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))

	# Hilt & crossguard
	img.fill_rect(Rect2i(11, 102, 10, 26), Color(0.32, 0.29, 0.34, 1.0))
	img.fill_rect(Rect2i(0, 96, 32, 7), Color(0.45, 0.4, 0.46, 1.0))
	# Greatsword blade & glowing ember edge
	img.fill_rect(Rect2i(8, 12, 16, 84), Color(0.3, 0.28, 0.34, 1.0))
	img.fill_rect(Rect2i(12, 2, 8, 12), Color(0.36, 0.33, 0.39, 1.0))
	img.fill_rect(Rect2i(13, 8, 6, 86), Color(1.0, 0.46, 0.12, 0.96))
	img.fill_rect(Rect2i(15, 12, 2, 78), Color(1.0, 0.9, 0.62, 1.0))

	return ImageTexture.create_from_image(img)
