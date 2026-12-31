# Copyright (c) 2026 Salvo Giangreco
# SPDX-License-Identifier: GPL-3.0-or-later

# SEC Floating Feature configuration file for Exynos 9820/9825 devices

# Enable USB-PD Passthrough (depends on platform/exynos9820/patches/kernel)
SEC_FLOATING_FEATURE_BATTERY_SUPPORT_PASS_THROUGH=TRUE

# Enable extra brightness feature
SEC_FLOATING_FEATURE_LCD_SUPPORT_EXTRA_BRIGHTNESS=TRUE

# Preserve some audio flags (not having these breaks system sound/volume)
SEC_FLOATING_FEATURE_AUDIO_SUPPORT_ADAPT_SOUND_CALL_PARAM=TRUE
SEC_FLOATING_FEATURE_AUDIO_SUPPORT_SITUATION_EXTENSION=TRUE
SEC_FLOATING_FEATURE_AUDIO_SUPPORT_TRANSITION_EFFECT=TRUE
SEC_FLOATING_FEATURE_AUDIO_SUPPORT_VOICE_TX_FOR_INCALL_MUSIC=TRUE
SEC_FLOATING_FEATURE_AUDIO_SUPPORT_VOLUME_MONITOR=DSP

# Screenshot with the power and volume down keys and the side button settings (One UI 8.5 needs this feature for both)
SEC_FLOATING_FEATURE_SETTINGS_SUPPORT_FUNCTION_KEY_MENU=TRUE

# Fix photo remaster (same as the A26, only the modes that have a model for this GPU)
SEC_FLOATING_FEATURE_SAIV_CONFIG_MIDAS=UPSCALE,LOWLIGHT,DEBLUR
