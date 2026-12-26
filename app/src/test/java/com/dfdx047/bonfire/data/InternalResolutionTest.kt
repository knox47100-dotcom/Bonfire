package com.dfdx047.bonfire.data

import org.junit.Assert.assertEquals
import org.junit.Test

class InternalResolutionTest {
    @Test
    fun nativeDs2LowResolutionsSurviveTomlReloadMapping() {
        assertEquals(InternalResolution.P360, InternalResolution.from(scale = 1, percent = 100, guestHeight = 360))
        assertEquals(InternalResolution.P540, InternalResolution.from(scale = 1, percent = 100, guestHeight = 540))
    }

    @Test
    fun regularScaleAndPercentMappingsRemainUnchanged() {
        assertEquals(InternalResolution.P360, InternalResolution.from(scale = 1, percent = 50))
        assertEquals(InternalResolution.P540, InternalResolution.from(scale = 1, percent = 75))
        assertEquals(InternalResolution.P720, InternalResolution.from(scale = 1, percent = 100))
        assertEquals(InternalResolution.P1440, InternalResolution.from(scale = 2, percent = 100))
        assertEquals(InternalResolution.P2160, InternalResolution.from(scale = 3, percent = 100))
    }
}
