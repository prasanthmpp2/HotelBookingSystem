package com.hotel;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

public class ValidationUtilTest {

    @Test
    public void parseIntStrict_valid() {
        assertEquals(42, ValidationUtil.parseIntStrict("42", "test"));
    }

    @Test
    public void parseIntStrict_invalid() {
        assertThrows(IllegalArgumentException.class, () -> ValidationUtil.parseIntStrict("abc", "n"));
    }

    @Test
    public void parseDoubleStrict_valid() {
        assertEquals(3.14, ValidationUtil.parseDoubleStrict("3.14", "d"), 0.0001);
    }

    @Test
    public void isValidDate_examples() {
        assertTrue(ValidationUtil.isValidDate("2026-12-01"));
        assertFalse(ValidationUtil.isValidDate("2026-13-01"));
        assertFalse(ValidationUtil.isValidDate("invalid-date"));
    }

    @Test
    public void isValidEmail_examples() {
        assertTrue(ValidationUtil.isValidEmail("guest@example.com"));
        assertTrue(ValidationUtil.isValidEmail("vip.guest+tag@grand-aurelia.org"));
        assertFalse(ValidationUtil.isValidEmail("plainaddress"));
        assertFalse(ValidationUtil.isValidEmail("@missingusername.com"));
    }

    @Test
    public void isValidDateRange_validAndInvalid() {
        assertTrue(ValidationUtil.isValidDateRange("2026-10-01", "2026-10-05"));
        assertFalse(ValidationUtil.isValidDateRange("2026-10-05", "2026-10-01"));
        assertFalse(ValidationUtil.isValidDateRange("2026-10-01", "2026-10-01"));
    }

    @Test
    public void escapeHtml_escaping() {
        assertEquals("&lt;script&gt;alert(&quot;xss&quot;)&lt;&#x2F;script&gt;",
                ValidationUtil.escapeHtml("<script>alert(\"xss\")</script>"));
    }
}
