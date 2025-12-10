package com.partysnap.util;

public class ImageUtil {
    // Placeholder for image processing Logic
    public static boolean isImage(String fileName) {
        return fileName != null && (fileName.endsWith(".png") || fileName.endsWith(".jpg"));
    }
}
