$code = @"
using System;
using System.Drawing;
using System.Drawing.Imaging;

public class ImageProcessor {
    public static void Process(string inPath, string outPath) {
        using (Image img = Image.FromFile(inPath))
        using (Bitmap original = new Bitmap(img)) {
            
            // Vamos cortar 10 pixels de cada lado para arrancar qualquer borda cinza desenhada
            int cropAmount = 10;
            Rectangle cropRect = new Rectangle(cropAmount, cropAmount, original.Width - (cropAmount * 2), original.Height - (cropAmount * 2));
            
            // Validação de segurança
            if (cropRect.Width <= 0 || cropRect.Height <= 0) {
                cropRect = new Rectangle(0, 0, original.Width, original.Height);
            }
            
            using (Bitmap cropped = original.Clone(cropRect, original.PixelFormat)) {
                for (int x = 0; x < cropped.Width; x++) {
                    for (int y = 0; y < cropped.Height; y++) {
                        Color c = cropped.GetPixel(x, y);
                        
                        // Substituição global agressiva de fundo claro (qualquer tom de branco/cinza muito claro)
                        if (c.R > 230 && c.G > 230 && c.B > 230) {
                            cropped.SetPixel(x, y, Color.Transparent);
                        }
                    }
                }
                cropped.Save(outPath, ImageFormat.Png);
            }
        }
    }
}
"@

Add-Type -TypeDefinition $code -ReferencedAssemblies System.Drawing
[ImageProcessor]::Process("c:\Users\Felipe\Desktop\Raizes\assets\logo.png", "c:\Users\Felipe\Desktop\Raizes\assets\logo_clean.png")
Move-Item -Force "c:\Users\Felipe\Desktop\Raizes\assets\logo_clean.png" "c:\Users\Felipe\Desktop\Raizes\assets\logo.png"
Write-Host "Success"