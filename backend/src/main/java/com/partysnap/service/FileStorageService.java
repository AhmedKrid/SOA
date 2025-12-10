package com.partysnap.service;

import jakarta.enterprise.context.ApplicationScoped;
import java.io.*;
import java.nio.file.*;
import java.util.UUID;
import java.util.logging.Logger;

/**
 * Service for handling file storage operations for uploaded photos.
 * Saves images to the file system and manages file paths.
 */
@ApplicationScoped
public class FileStorageService {

    private static final Logger logger = Logger.getLogger(FileStorageService.class.getName());

    // Configure upload directory - can be overridden via system property
    private static final String UPLOAD_DIR = System.getProperty("partysnap.upload.dir",
            System.getProperty("user.home") + "/partysnap-uploads/photos");

    public FileStorageService() {
        // Create upload directory if it doesn't exist
        try {
            Files.createDirectories(Paths.get(UPLOAD_DIR));
            logger.info("Upload directory initialized: " + UPLOAD_DIR);
        } catch (IOException e) {
            logger.severe("Could not create upload directory: " + e.getMessage());
            throw new RuntimeException("Could not create upload directory", e);
        }
    }

    /**
     * Save image file to disk
     * 
     * @param imageData Byte array of image data
     * @param partyId   Party ID for organizing files
     * @param extension File extension (e.g., "jpg", "png")
     * @return Relative path to saved file
     */
    public String saveImage(byte[] imageData, Long partyId, String extension) throws IOException {
        // Create party-specific directory
        String partyDir = UPLOAD_DIR + "/party_" + partyId;
        Files.createDirectories(Paths.get(partyDir));

        // Generate unique filename
        String filename = "photo_" + System.currentTimeMillis() + "_" + UUID.randomUUID() + "." + extension;
        String filePath = partyDir + "/" + filename;

        // Write file
        Files.write(Paths.get(filePath), imageData);
        logger.info("Saved image: " + filePath + " (" + imageData.length + " bytes)");

        // Return relative path for database
        return "/uploads/photos/party_" + partyId + "/" + filename;
    }

    /**
     * Save Base64 encoded image
     * 
     * @param base64Data Base64 string (with or without data URI prefix)
     * @param partyId    Party ID for organizing files
     * @return Relative path to saved file
     */
    public String saveBase64Image(String base64Data, Long partyId) throws IOException {
        if (base64Data == null || base64Data.isEmpty()) {
            throw new IllegalArgumentException("Base64 data cannot be null or empty");
        }

        // Detect image type from data URI
        String extension = "jpg"; // default
        if (base64Data.startsWith("data:image/")) {
            if (base64Data.contains("image/png")) {
                extension = "png";
            } else if (base64Data.contains("image/gif")) {
                extension = "gif";
            } else if (base64Data.contains("image/webp")) {
                extension = "webp";
            }
        }

        // Remove data:image/jpeg;base64, prefix if present
        String base64Image = base64Data.replaceFirst("^data:image/[^;]+;base64,", "");

        // Decode Base64
        byte[] imageBytes = java.util.Base64.getDecoder().decode(base64Image);

        return saveImage(imageBytes, partyId, extension);
    }

    /**
     * Delete image file from disk
     * 
     * @param imageUrl Relative path from database
     * @return true if file was deleted, false if file didn't exist
     */
    public boolean deleteImage(String imageUrl) {
        try {
            String fullPath = getFullPath(imageUrl);
            boolean deleted = Files.deleteIfExists(Paths.get(fullPath));
            if (deleted) {
                logger.info("Deleted image: " + fullPath);
            }
            return deleted;
        } catch (IOException e) {
            logger.warning("Failed to delete image: " + imageUrl + " - " + e.getMessage());
            return false;
        }
    }

    /**
     * Get full file system path from relative URL
     * 
     * @param imageUrl Relative path from database
     * @return Full file system path
     */
    public String getFullPath(String imageUrl) {
        return UPLOAD_DIR + imageUrl.replace("/uploads/photos", "");
    }

    /**
     * Check if image file exists
     * 
     * @param imageUrl Relative path from database
     * @return true if file exists
     */
    public boolean imageExists(String imageUrl) {
        String fullPath = getFullPath(imageUrl);
        return Files.exists(Paths.get(fullPath));
    }

    /**
     * Get image file as byte array
     * 
     * @param imageUrl Relative path from database
     * @return Byte array of image data
     */
    public byte[] getImageBytes(String imageUrl) throws IOException {
        String fullPath = getFullPath(imageUrl);
        return Files.readAllBytes(Paths.get(fullPath));
    }

    /**
     * Get upload directory path
     * 
     * @return Upload directory path
     */
    public String getUploadDirectory() {
        return UPLOAD_DIR;
    }

    /**
     * Delete all photos for a party
     * 
     * @param partyId Party ID
     * @return Number of files deleted
     */
    public int deletePartyPhotos(Long partyId) {
        String partyDir = UPLOAD_DIR + "/party_" + partyId;
        Path path = Paths.get(partyDir);

        if (!Files.exists(path)) {
            return 0;
        }

        int deletedCount = 0;
        try (var stream = Files.list(path)) {
            deletedCount = (int) stream
                    .filter(Files::isRegularFile)
                    .peek(file -> {
                        try {
                            Files.delete(file);
                            logger.info("Deleted: " + file);
                        } catch (IOException e) {
                            logger.warning("Failed to delete: " + file);
                        }
                    })
                    .count();

            // Delete directory if empty
            if (Files.list(path).count() == 0) {
                Files.delete(path);
                logger.info("Deleted empty directory: " + partyDir);
            }
        } catch (IOException e) {
            logger.warning("Failed to delete party photos: " + e.getMessage());
        }

        return deletedCount;
    }
}
