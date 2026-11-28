extends RefCounted
## Splits text into page-sized chunks. Pure: no scene needed. Preload it; no class_name on purpose.

## Splits text into page chunks that fit width x max_lines at the given font size.
## Words wrap greedily; "\n\n" starts a new paragraph (blank line between paragraphs, dropped at the
## top of a page); the first page may hold a different number of lines (first_max_lines, default the same); a single word wider than the line is split by characters. Chunks use "\n" line
## breaks, ready for a Label with autowrap off. Empty text gives one empty chunk.
static func paginate(text: String, font: Font, font_size: int, width: float, max_lines: int, first_max_lines := -1) -> PackedStringArray:
	max_lines = maxi(max_lines, 1)
	var limit := max_lines if first_max_lines < 1 else first_max_lines
	var lines: PackedStringArray = []
	var paragraphs := text.replace("\r\n", "\n").split("\n\n")
	for p in paragraphs.size():
		if p > 0:
			lines.append("")
		for raw in paragraphs[p].split("\n"):
			lines.append_array(_wrap(raw, font, font_size, width))
	var pages: PackedStringArray = []
	var cur: PackedStringArray = []
	for ln in lines:
		if ln == "" and cur.is_empty():
			continue
		if cur.size() >= limit:
			pages.append("\n".join(cur))
			limit = max_lines
			cur = []
			if ln == "":
				continue
		cur.append(ln)
	while not cur.is_empty() and cur[cur.size() - 1] == "":
		cur.remove_at(cur.size() - 1)
	if not cur.is_empty() or pages.is_empty():
		pages.append("\n".join(cur))
	return pages


static func lines_that_fit(font: Font, font_size: int, height: float) -> int:
	return maxi(int(floor(height / maxf(font.get_height(font_size), 1.0))), 1)


static func _width(s: String, font: Font, size: int) -> float:
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	if w <= 0.0 and s.length() > 0:
		w = s.length() * size * 0.5  # a text server that measures nothing: keep it deterministic
	return w


static func _wrap(paragraph: String, font: Font, size: int, width: float) -> PackedStringArray:
	var out: PackedStringArray = []
	var line := ""
	for word in paragraph.split(" ", false):
		var w: String = word
		var trial: String = w if line == "" else line + " " + w
		if _width(trial, font, size) <= width:
			line = trial
			continue
		if line != "":
			out.append(line)
			line = ""
		while _width(w, font, size) > width and w.length() > 1:
			var n := 1
			while n < w.length() and _width(w.left(n + 1), font, size) <= width:
				n += 1
			out.append(w.left(n))
			w = w.substr(n)
		line = w
	if line != "" or out.is_empty():
		out.append(line)
	return out
