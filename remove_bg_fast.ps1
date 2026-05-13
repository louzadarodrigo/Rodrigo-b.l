$code = @"
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Collections.Generic;

public class ImageProcessor {
    public static void Process(string inPath, string outPath) {
        using (Bitmap bmp = new Bitmap(Image.FromFile(inPath))) {
            int w = bmp.Width;
            int h = bmp.Height;
            bool[,] visited = new bool[w, h];
            Queue<Point> q = new Queue<Point>();

            for (int x = 0; x < w; x++) {
                if (IsBg(bmp.GetPixel(x, 0))) q.Enqueue(new Point(x, 0));
                if (IsBg(bmp.GetPixel(x, h - 1))) q.Enqueue(new Point(x, h - 1));
            }
            for (int y = 0; y < h; y++) {
                if (IsBg(bmp.GetPixel(0, y))) q.Enqueue(new Point(0, y));
                if (IsBg(bmp.GetPixel(w - 1, y))) q.Enqueue(new Point(w - 1, y));
            }

            while (q.Count > 0) {
                Point p = q.Dequeue();
                int x = p.X;
                int y = p.Y;

                if (x < 0 || x >= w || y < 0 || y >= h) continue;
                if (visited[x, y]) continue;
                visited[x, y] = true;

                Color c = bmp.GetPixel(x, y);
                if (IsBg(c)) {
                    bmp.SetPixel(x, y, Color.Transparent);
                    q.Enqueue(new Point(x - 1, y));
                    q.Enqueue(new Point(x + 1, y));
                    q.Enqueue(new Point(x, y - 1));
                    q.Enqueue(new Point(x, y + 1));
                }
            }
            bmp.Save(outPath, ImageFormat.Png);
        }
    }

    private static bool IsBg(Color c) {
        return c.R > 210 && c.G > 210 && c.B > 210 && c.A > 0;
    }
}
"@

Add-Type -TypeDefinition $code -ReferencedAssemblies System.Drawing
[ImageProcessor]::Process("c:\Users\Felipe\Desktop\Raizes\assets\logo.png", "c:\Users\Felipe\Desktop\Raizes\assets\logo_transparent.png")
Move-Item -Force "c:\Users\Felipe\Desktop\Raizes\assets\logo_transparent.png" "c:\Users\Felipe\Desktop\Raizes\assets\logo.png"
Write-Host "Success"