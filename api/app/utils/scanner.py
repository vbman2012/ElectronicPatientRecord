import cv2
import numpy as np
from PIL import Image
import io
import pytesseract

def order_points(pts):
    """
    Orders coordinates as: top-left, top-right, bottom-right, bottom-left.
    """
    rect = np.zeros((4, 2), dtype="float32")
    
    # top-left has the minimum sum, bottom-right has the maximum sum
    s = pts.sum(axis=1)
    rect[0] = pts[np.argmin(s)]
    rect[2] = pts[np.argmax(s)]
    
    # top-right has the minimum difference, bottom-left has the maximum difference
    diff = np.diff(pts, axis=1)
    rect[1] = pts[np.argmin(diff)]
    rect[3] = pts[np.argmax(diff)]
    
    return rect

def four_point_transform(image, pts):
    """
    Performs a perspective transform on a quadrilateral to obtain a bird's-eye view.
    """
    rect = order_points(pts)
    (tl, tr, br, bl) = rect
    
    # Compute the width of the new image
    widthA = np.sqrt(((br[0] - bl[0]) ** 2) + ((br[1] - bl[1]) ** 2))
    widthB = np.sqrt(((tr[0] - tl[0]) ** 2) + ((tr[1] - tl[1]) ** 2))
    maxWidth = max(int(widthA), int(widthB))
    
    # Compute the height of the new image
    heightA = np.sqrt(((tr[0] - br[0]) ** 2) + ((tr[1] - br[1]) ** 2))
    heightB = np.sqrt(((tl[0] - bl[0]) ** 2) + ((tl[1] - bl[1]) ** 2))
    maxHeight = max(int(heightA), int(heightB))
    
    # Destination points for the top-down view
    dst = np.array([
        [0, 0],
        [maxWidth - 1, 0],
        [maxWidth - 1, maxHeight - 1],
        [0, maxHeight - 1]
    ], dtype="float32")
    
    # Compute the perspective transform matrix and warp the image
    M = cv2.getPerspectiveTransform(rect, dst)
    warped = cv2.warpPerspective(image, M, (maxWidth, maxHeight))
    
    return warped

def process_scan(
    image_bytes: bytes, 
    mode: str = "color_enhanced", 
    auto_crop: bool = True
) -> np.ndarray:
    """
    Decodes an image, applies optional auto-crop/perspective correction,
    and enhances lighting/contrast. Returns a BGR OpenCV image.
    """
    # 1. Decode image from bytes
    nparr = np.frombuffer(image_bytes, np.uint8)
    img = cv2.imdecode(nparr, cv2.IMREAD_COLOR)
    if img is None:
        raise ValueError("Failed to decode image bytes")
        
    orig = img.copy()
    h, w = img.shape[:2]
    
    # 2. Document boundary detection (Perspective Correction)
    if auto_crop:
        # Resize to a standard height for faster and more consistent edge detection
        ratio = h / 500.0
        img_resized = cv2.resize(img, (int(w / ratio), 500))
        
        # Convert to grayscale, blur to remove noise, and perform edge detection
        gray = cv2.cvtColor(img_resized, cv2.COLOR_BGR2GRAY)
        blurred = cv2.GaussianBlur(gray, (5, 5), 0)
        edged = cv2.Canny(blurred, 75, 200)
        
        # Find contours and keep the largest ones
        contours, _ = cv2.findContours(edged.copy(), cv2.RETR_LIST, cv2.CHAIN_APPROX_SIMPLE)
        contours = sorted(contours, key=cv2.contourArea, reverse=True)[:5]
        
        doc_contour = None
        for c in contours:
            peri = cv2.arcLength(c, True)
            approx = cv2.approxPolyDP(c, 0.02 * peri, True)
            
            # If the contour has four points, we assume we found the document outline
            if len(approx) == 4:
                doc_contour = approx
                break
                
        if doc_contour is not None:
            # Re-scale contour points to original image size
            pts = doc_contour.reshape(4, 2) * ratio
            warped = four_point_transform(orig, pts)
        else:
            # Fallback to original if no suitable 4-point contour is found
            warped = orig
    else:
        warped = orig
        
    # 3. Enhance lighting and contrast
    if mode == "black_and_white":
        # Grayscale -> Adaptive Thresholding for crisp black-and-white print output
        warped_gray = cv2.cvtColor(warped, cv2.COLOR_BGR2GRAY)
        enhanced = cv2.adaptiveThreshold(
            warped_gray, 255, cv2.ADAPTIVE_THRESH_GAUSSIAN_C, cv2.THRESH_BINARY, 15, 8
        )
    elif mode == "color_enhanced":
        # Equalize lightness using CLAHE in LAB color space (preserves natural hues)
        lab = cv2.cvtColor(warped, cv2.COLOR_BGR2LAB)
        l, a, b = cv2.split(lab)
        clahe = cv2.createCLAHE(clipLimit=3.0, tileGridSize=(8, 8))
        cl = clahe.apply(l)
        enhanced_lab = cv2.merge((cl, a, b))
        enhanced = cv2.cvtColor(enhanced_lab, cv2.COLOR_LAB2BGR)
    else:
        # Original colors
        enhanced = warped
        
    return enhanced

def run_ocr(image_np: np.ndarray, lang: str = "eng+ara") -> str:
    """
    Runs Tesseract OCR on a BGR numpy image.
    Supports multi-language string like 'eng+ara'.
    """
    # Convert OpenCV BGR to RGB for PIL/Tesseract
    if len(image_np.shape) == 2:  # Grayscale
        rgb = cv2.cvtColor(image_np, cv2.COLOR_GRAY2RGB)
    else:
        rgb = cv2.cvtColor(image_np, cv2.COLOR_BGR2RGB)
        
    pil_img = Image.fromarray(rgb)
    
    # Run OCR with Tesseract
    try:
        text = pytesseract.image_to_string(pil_img, lang=lang)
        return text.strip()
    except Exception as e:
        print(f"OCR failed: {e}")
        return ""

def convert_image_to_pdf(image_np: np.ndarray) -> bytes:
    """
    Converts a BGR numpy image into PDF bytes.
    """
    if len(image_np.shape) == 2:
        rgb = cv2.cvtColor(image_np, cv2.COLOR_GRAY2RGB)
    else:
        rgb = cv2.cvtColor(image_np, cv2.COLOR_BGR2RGB)
        
    pil_img = Image.fromarray(rgb)
    pdf_io = io.BytesIO()
    pil_img.save(pdf_io, format="PDF")
    return pdf_io.getvalue()
