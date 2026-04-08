package com.library.utils;

import org.mindrot.jbcrypt.BCrypt;

/**
 * PasswordUtil – wraps jBCrypt for hashing and verification.
 */
public final class PasswordUtil {

    private static final int BCRYPT_COST = 12;

    private PasswordUtil() { /* utility class */ }

    /**
     * Hash a plain-text password with BCrypt.
     *
     * @param plainText the raw password
     * @return the BCrypt hash
     */
    public static String hash(String plainText) {
        return BCrypt.hashpw(plainText, BCrypt.gensalt(BCRYPT_COST));
    }

    /**
     * Verify a plain-text password against a BCrypt hash.
     *
     * @param plainText the raw password entered by the user
     * @param hashed    the stored hash
     * @return true if they match
     */
    public static boolean verify(String plainText, String hashed) {
        if (plainText == null || hashed == null) return false;
        return BCrypt.checkpw(plainText, hashed);
    }
}
