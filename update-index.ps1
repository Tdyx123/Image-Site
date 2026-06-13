$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$ImagesDir = Join-Path $Root "images"
$OutputFile = Join-Path $Root "index.html"

if (-not (Test-Path $ImagesDir)) {
    New-Item -ItemType Directory -Path $ImagesDir | Out-Null
    Write-Host "Created images directory: $ImagesDir"
}

$extensions = @(".jpg", ".jpeg", ".png", ".gif", ".webp", ".avif")

$images = Get-ChildItem -Path $ImagesDir -File |
    Where-Object { $extensions -contains $_.Extension.ToLowerInvariant() } |
    Sort-Object Name

if ($images.Count -eq 0) {
    $galleryItems = @"
    <div class="empty">
      <p>images 文件夹下还没有图片。</p>
      <p>请放入 jpg / jpeg / png / gif / webp / avif 图片后重新运行 update-index.ps1。</p>
    </div>
"@
} else {
    $galleryItems = ($images | ForEach-Object {
        $fileName = $_.Name
        $src = "./images/$([System.Uri]::EscapeDataString($fileName))"
        $alt = [System.Net.WebUtility]::HtmlEncode([System.IO.Path]::GetFileNameWithoutExtension($fileName))

@"
    <button class="card" type="button" data-src="$src" data-alt="$alt" aria-label="查看 $alt">
      <img src="$src" alt="$alt" loading="lazy" />
    </button>
"@
    }) -join "`n"
}

$html = @"
<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Image Gallery</title>

  <style>
    * {
      box-sizing: border-box;
    }

    html,
    body {
      margin: 0;
      padding: 0;
      background: #111;
      color: #f5f5f5;
      font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
    }

    body.no-scroll {
      overflow: hidden;
    }

    .page {
      width: min(1280px, 100%);
      margin: 0 auto;
      padding: 24px;
    }

    .title {
      margin: 0 0 24px;
      font-size: 28px;
      font-weight: 600;
      letter-spacing: 0.02em;
    }

    .gallery {
      display: grid;
      grid-template-columns: repeat(3, minmax(0, 1fr));
      gap: 16px;
    }

    .card {
      display: block;
      width: 100%;
      padding: 0;
      border: none;
      border-radius: 12px;
      overflow: hidden;
      background: #222;
      cursor: zoom-in;
      aspect-ratio: 1 / 1;
    }

    .card img {
      display: block;
      width: 100%;
      height: 100%;
      object-fit: cover;
      transition: transform 0.2s ease, opacity 0.2s ease;
    }

    .card:hover img {
      transform: scale(1.04);
      opacity: 0.92;
    }

    .empty {
      grid-column: 1 / -1;
      padding: 48px 24px;
      border: 1px dashed #555;
      border-radius: 12px;
      text-align: center;
      color: #aaa;
    }

    .overlay {
      position: fixed;
      inset: 0;
      z-index: 999;
      display: none;
      align-items: center;
      justify-content: center;
      padding: 32px;
      background: rgba(0, 0, 0, 0.9);
    }

    .overlay.open {
      display: flex;
    }

    .overlay-inner {
      position: relative;
      width: 100%;
      height: 100%;
      display: flex;
      align-items: center;
      justify-content: center;
    }

    .overlay-image {
      max-width: 100%;
      max-height: 100%;
      object-fit: contain;
      border-radius: 8px;
      box-shadow: 0 20px 80px rgba(0, 0, 0, 0.6);
    }

    .overlay-caption {
      position: fixed;
      left: 24px;
      bottom: 20px;
      max-width: calc(100vw - 48px);
      color: #ddd;
      font-size: 14px;
      word-break: break-all;
    }

    .close-button {
      position: fixed;
      top: 20px;
      right: 20px;
      width: 44px;
      height: 44px;
      border: none;
      border-radius: 999px;
      background: rgba(255, 255, 255, 0.14);
      color: #fff;
      font-size: 28px;
      line-height: 1;
      cursor: pointer;
    }

    .close-button:hover {
      background: rgba(255, 255, 255, 0.24);
    }

    @media (max-width: 800px) {
      .gallery {
        grid-template-columns: repeat(2, minmax(0, 1fr));
      }

      .page {
        padding: 16px;
      }
    }

    @media (max-width: 480px) {
      .gallery {
        grid-template-columns: 1fr;
      }
    }
  </style>
</head>

<body>
  <main class="page">
    <h1 class="title">Image Gallery</h1>

    <section class="gallery">
$galleryItems
    </section>
  </main>

  <div class="overlay" aria-hidden="true">
    <div class="overlay-inner">
      <button class="close-button" type="button" aria-label="关闭">×</button>
      <img class="overlay-image" alt="" />
      <div class="overlay-caption"></div>
    </div>
  </div>

  <script>
    const overlay = document.querySelector(".overlay");
    const overlayImage = document.querySelector(".overlay-image");
    const overlayCaption = document.querySelector(".overlay-caption");
    const closeButton = document.querySelector(".close-button");

    let lastFocusedElement = null;

    function openOverlay(src, alt) {
      lastFocusedElement = document.activeElement;

      overlayImage.src = src;
      overlayImage.alt = alt;
      overlayCaption.textContent = alt;

      overlay.classList.add("open");
      overlay.setAttribute("aria-hidden", "false");
      document.body.classList.add("no-scroll");

      closeButton.focus();
    }

    function closeOverlay() {
      overlay.classList.remove("open");
      overlay.setAttribute("aria-hidden", "true");
      document.body.classList.remove("no-scroll");

      overlayImage.removeAttribute("src");
      overlayImage.alt = "";
      overlayCaption.textContent = "";

      if (lastFocusedElement) {
        lastFocusedElement.focus();
      }
    }

    document.querySelectorAll(".card").forEach((card) => {
      card.addEventListener("click", () => {
        const src = card.getAttribute("data-src");
        const alt = card.getAttribute("data-alt") || "";
        openOverlay(src, alt);
      });
    });

    closeButton.addEventListener("click", closeOverlay);

    overlay.addEventListener("click", (event) => {
      if (event.target === overlay || event.target.classList.contains("overlay-inner")) {
        closeOverlay();
      }
    });

    document.addEventListener("keydown", (event) => {
      if (event.key === "Escape" && overlay.classList.contains("open")) {
        closeOverlay();
      }
    });
  </script>
</body>
</html>
"@

Set-Content -Path $OutputFile -Value $html -Encoding UTF8

Write-Host "index.html generated successfully."
Write-Host "Image count: $($images.Count)"