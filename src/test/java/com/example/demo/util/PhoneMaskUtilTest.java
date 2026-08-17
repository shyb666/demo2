package com.example.demo.util;

import org.junit.jupiter.api.Assertions;
import org.junit.jupiter.api.Test;

class PhoneMaskUtilTest {

    @Test
    void shouldMaskPhoneNumber() {
        Assertions.assertEquals("138****5678", PhoneMaskUtil.mask("13812345678"));
    }

    @Test
    void shouldReturnOriginalWhenPhoneTooShort() {
        Assertions.assertEquals("12345", PhoneMaskUtil.mask("12345"));
    }
}
