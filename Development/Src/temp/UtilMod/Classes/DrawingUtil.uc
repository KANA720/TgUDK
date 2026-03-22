class DrawingUtil extends Object;

var array<int> rgb;

public function initDU() {
	rgb.AddItem(114);
	rgb.AddItem(198);
	rgb.AddItem(109);
}

public function drawText(Canvas Canvas, string text, int x, int y, int r, int g, int b, bool shadow, bool isSelected, bool isTogglable) {
	if(isSelected && isTogglable) {
		r = rgb[0];
		g = rgb[1];
		b = rgb[2];
	}
	if (shadow) {
		Canvas.SetDrawColor(0, 0, 0, 255); // Set shadow color
		Canvas.SetPos(x + 1, y + 1); // Set shadow position slightly offset
		Canvas.DrawText(text); // Draw shadow text slightly offset
	}
	Canvas.SetDrawColor(r, g, b, 255); // Set the color for the text
	Canvas.SetPos(x, y); // Set the position for the text
	Canvas.DrawText(text); // Draw the text at the specified position
}

public function drawRect(Canvas canvas, float x, float y, float width, float height, int r, int g, int b, int a) {
	Canvas.SetDrawColor(r, g, b, a);
	Canvas.SetPos(x, y);
	Canvas.DrawTile(Texture'EngineResources.WhiteSquareTexture', width, height, 0, 0, 1, 1);
}

public function drawRectWithBorder(Canvas canvas, float x, float y, float width, float height, int r, int g, int b, int a, int bR, int bG, int bB, int bA) {
	Canvas.SetDrawColor(r, g, b, a); // Set the color for the rectangle
	Canvas.SetPos(x, y);
	Canvas.DrawTile(Texture'EngineResources.WhiteSquareTexture', width, height, 0, 0, 1, 1);
	Canvas.SetDrawColor(bR, bG, bB, bA); // Set the color for the border
	Canvas.DrawBox(width, height); // Draw a box for the border
}