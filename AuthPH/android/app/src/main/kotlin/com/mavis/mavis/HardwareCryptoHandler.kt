package com.mavis.mavis

import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyInfo
import android.security.keystore.KeyPermanentlyInvalidatedException
import android.security.keystore.KeyProperties
import android.security.keystore.StrongBoxUnavailableException
import android.util.Base64
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import androidx.fragment.app.FragmentActivity
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import java.security.KeyFactory
import java.security.KeyPairGenerator
import java.security.KeyStore
import java.security.PrivateKey
import java.security.Signature
import java.security.spec.ECGenParameterSpec
import java.security.spec.PKCS8EncodedKeySpec
import java.time.Instant
import java.util.UUID

/**
 * Native Android keystore + StrongBox/TEE + BiometricPrompt handler for MAVIS.
 * Private keys never cross into Dart; all key generation and ECDSA P-256 signing stay native.
 */
class HardwareCryptoHandler(
    private val activity: FragmentActivity,
) : MethodChannel.MethodCallHandler {

    companion object {
        private const val CHANNEL_NAME = "com.mavis.app/hardware_crypto"
        private const val ANDROID_KEYSTORE = "AndroidKeyStore"
        private const val PREFS_NAME = "mavis_hardware_keys"
        private const val KEY_ACTIVE_ID = "active_key_id"
        private const val KEY_RECORDS_PREFIX = "key_record_"
        private const val ALIAS_PREFIX = "mavis_signing_key_"
    }

    private var channel: MethodChannel? = null
    private val prefs by lazy {
        activity.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    }

    fun register(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL_NAME).also {
            it.setMethodCallHandler(this)
        }
    }

    fun dispose() {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "generateOrLoadKey" -> {
                val requireBiometrics = call.argument<Boolean>("requireBiometrics") ?: true
                handleGenerateOrLoadKey(requireBiometrics, result)
            }
            "getActiveKeyInfo" -> {
                val activeId = prefs.getString(KEY_ACTIVE_ID, null)
                if (activeId == null) {
                    result.success(null)
                } else {
                    result.success(loadRecordAsMap(activeId))
                }
            }
            "rotateKey" -> {
                val requireBiometrics = call.argument<Boolean>("requireBiometrics") ?: true
                handleRotateKey(requireBiometrics, result)
            }
            "signPayload" -> {
                val keyId = call.argument<String>("keyId")
                val payloadBytes = call.argument<ByteArray>("payloadBytes")
                val promptTitle = call.argument<String>("promptTitle") ?: "Sign Certificate of Capture"
                val promptSubtitle = call.argument<String>("promptSubtitle")
                    ?: "Confirm identity to sign with your hardware key"
                val requireBiometrics = call.argument<Boolean>("requireBiometrics") ?: true
                if (keyId.isNullOrBlank() || payloadBytes == null) {
                    result.error("INVALID_ARGS", "keyId and payloadBytes are required", null)
                    return
                }
                handleSignPayload(
                    keyId = keyId,
                    payloadBytes = payloadBytes,
                    promptTitle = promptTitle,
                    promptSubtitle = promptSubtitle,
                    requireBiometrics = requireBiometrics,
                    result = result,
                )
            }
            "isBiometricAvailable" -> {
                result.success(canAuthenticateWithBiometricsOrCredential() != AuthCapability.NONE)
            }
            "getSecurityCapabilities" -> {
                val capability = canAuthenticateWithBiometricsOrCredential()
                val hasStrongBox = Build.VERSION.SDK_INT >= Build.VERSION_CODES.P &&
                    activity.packageManager.hasSystemFeature(PackageManager.FEATURE_STRONGBOX_KEYSTORE)
                result.success(
                    mapOf(
                        "biometricEnrolled" to (capability == AuthCapability.BIOMETRIC_STRONG),
                        "deviceCredentialAvailable" to (capability != AuthCapability.NONE),
                        "strongBoxSupported" to hasStrongBox,
                    )
                )
            }
            else -> result.notImplemented()
        }
    }

    private enum class AuthCapability {
        BIOMETRIC_STRONG,
        BIOMETRIC_OR_CREDENTIAL,
        NONE,
    }

    private fun canAuthenticateWithBiometricsOrCredential(): AuthCapability {
        val manager = BiometricManager.from(activity)
        val strong = manager.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_STRONG)
        if (strong == BiometricManager.BIOMETRIC_SUCCESS) {
            return AuthCapability.BIOMETRIC_STRONG
        }
        val anyCred = manager.canAuthenticate(
            BiometricManager.Authenticators.BIOMETRIC_STRONG or
                BiometricManager.Authenticators.DEVICE_CREDENTIAL
        )
        if (anyCred == BiometricManager.BIOMETRIC_SUCCESS) {
            return AuthCapability.BIOMETRIC_OR_CREDENTIAL
        }
        return AuthCapability.NONE
    }

    private fun handleGenerateOrLoadKey(requireBiometrics: Boolean, result: MethodChannel.Result) {
        val activeId = prefs.getString(KEY_ACTIVE_ID, null)
        if (activeId != null) {
            val existing = loadRecordAsMap(activeId)
            if (existing != null && keyExists(activeId, existing["hardwareBacked"] as Boolean)) {
                result.success(existing)
                return
            }
        }
        handleRotateKey(requireBiometrics, result)
    }

    private fun handleRotateKey(requireBiometrics: Boolean, result: MethodChannel.Result) {
        try {
            val keyId = UUID.randomUUID().toString()
            val createdAt = Instant.now().toString()
            val authCapability = if (requireBiometrics) {
                canAuthenticateWithBiometricsOrCredential()
            } else {
                AuthCapability.NONE
            }

            val created = createKeyPair(keyId, authCapability)
            val record = JSONObject().apply {
                put("keyId", keyId)
                put("publicKeySpkiBase64", created.publicKeySpkiBase64)
                put("hardwareBacked", created.hardwareBacked)
                put("securityLevel", created.securityLevel)
                put("createdAt", createdAt)
                put("biometricProtected", created.biometricProtected)
                if (created.softwarePrivateKeyBase64 != null) {
                    put("softwarePrivateKeyBase64", created.softwarePrivateKeyBase64)
                }
            }

            prefs.edit()
                .putString(KEY_RECORDS_PREFIX + keyId, record.toString())
                .putString(KEY_ACTIVE_ID, keyId)
                .apply()

            result.success(loadRecordAsMap(keyId))
        } catch (e: Exception) {
            result.error("KEY_GEN_FAILED", e.message ?: "Failed to generate signing key", null)
        }
    }

    private data class CreatedKeyResult(
        val publicKeySpkiBase64: String,
        val hardwareBacked: Boolean,
        val securityLevel: String,
        val biometricProtected: Boolean,
        val softwarePrivateKeyBase64: String? = null,
    )

    private fun createKeyPair(keyId: String, authCapability: AuthCapability): CreatedKeyResult {
        val alias = ALIAS_PREFIX + keyId
        val hasStrongBoxFeature = Build.VERSION.SDK_INT >= Build.VERSION_CODES.P &&
            activity.packageManager.hasSystemFeature(PackageManager.FEATURE_STRONGBOX_KEYSTORE)

        if (hasStrongBoxFeature) {
            try {
                return generateInAndroidKeyStore(
                    alias = alias,
                    useStrongBox = true,
                    authCapability = authCapability,
                )
            } catch (_: StrongBoxUnavailableException) {
                // Fall back to TEE below.
            } catch (_: Exception) {
                // Some devices throw ProviderException when StrongBox is misconfigured; fall back to TEE.
            }
        }

        try {
            return generateInAndroidKeyStore(
                alias = alias,
                useStrongBox = false,
                authCapability = authCapability,
            )
        } catch (_: Exception) {
            // Final fallback: non-hardware software key (loudly flagged as hardwareBacked = false).
            val kpg = KeyPairGenerator.getInstance("EC")
            kpg.initialize(ECGenParameterSpec("secp256r1"))
            val kp = kpg.generateKeyPair()
            return CreatedKeyResult(
                publicKeySpkiBase64 = Base64.encodeToString(kp.public.encoded, Base64.NO_WRAP),
                hardwareBacked = false,
                securityLevel = "software",
                biometricProtected = false,
                softwarePrivateKeyBase64 = Base64.encodeToString(kp.private.encoded, Base64.NO_WRAP),
            )
        }
    }

    private fun generateInAndroidKeyStore(
        alias: String,
        useStrongBox: Boolean,
        authCapability: AuthCapability,
    ): CreatedKeyResult {
        val kpg = KeyPairGenerator.getInstance(KeyProperties.KEY_ALGORITHM_EC, ANDROID_KEYSTORE)
        val builder = KeyGenParameterSpec.Builder(alias, KeyProperties.PURPOSE_SIGN)
            .setAlgorithmParameterSpec(ECGenParameterSpec("secp256r1"))
            .setDigests(KeyProperties.DIGEST_SHA256)

        if (useStrongBox && Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            builder.setIsStrongBoxBacked(true)
        }

        var biometricProtected = false
        when (authCapability) {
            AuthCapability.BIOMETRIC_STRONG -> {
                builder.setUserAuthenticationRequired(true)
                builder.setInvalidatedByBiometricEnrollment(false)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                    builder.setUserAuthenticationParameters(
                        0,
                        KeyProperties.AUTH_BIOMETRIC_STRONG,
                    )
                } else {
                    @Suppress("DEPRECATION")
                    builder.setUserAuthenticationValidityDurationSeconds(-1)
                }
                biometricProtected = true
            }
            AuthCapability.BIOMETRIC_OR_CREDENTIAL -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                    builder.setUserAuthenticationRequired(true)
                    builder.setInvalidatedByBiometricEnrollment(false)
                    builder.setUserAuthenticationParameters(
                        0,
                        KeyProperties.AUTH_BIOMETRIC_STRONG or KeyProperties.AUTH_DEVICE_CREDENTIAL,
                    )
                    biometricProtected = true
                }
            }
            AuthCapability.NONE -> Unit
        }

        kpg.initialize(builder.build())
        val kp = kpg.generateKeyPair()

        val (hardwareBacked, securityLevel) = inspectKeySecurity(kp.private)
        return CreatedKeyResult(
            publicKeySpkiBase64 = Base64.encodeToString(kp.public.encoded, Base64.NO_WRAP),
            hardwareBacked = hardwareBacked,
            securityLevel = securityLevel,
            biometricProtected = biometricProtected,
        )
    }

    private fun inspectKeySecurity(privateKey: PrivateKey): Pair<Boolean, String> {
        return try {
            val factory = KeyFactory.getInstance(privateKey.algorithm, ANDROID_KEYSTORE)
            val keyInfo = factory.getKeySpec(privateKey, KeyInfo::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                when (keyInfo.securityLevel) {
                    KeyProperties.SECURITY_LEVEL_STRONGBOX -> Pair(true, "strongbox")
                    KeyProperties.SECURITY_LEVEL_TRUSTED_ENVIRONMENT -> Pair(true, "tee")
                    KeyProperties.SECURITY_LEVEL_SOFTWARE -> Pair(false, "software")
                    else -> {
                        @Suppress("DEPRECATION")
                        val inside = keyInfo.isInsideSecureHardware
                        Pair(inside, if (inside) "tee" else "software")
                    }
                }
            } else {
                @Suppress("DEPRECATION")
                val inside = keyInfo.isInsideSecureHardware
                Pair(inside, if (inside) "tee" else "software")
            }
        } catch (_: Exception) {
            Pair(false, "software")
        }
    }

    private fun keyExists(keyId: String, hardwareBacked: Boolean): Boolean {
        val raw = prefs.getString(KEY_RECORDS_PREFIX + keyId, null) ?: return false
        val json = JSONObject(raw)
        if (json.has("softwarePrivateKeyBase64")) {
            return true
        }
        return try {
            val ks = KeyStore.getInstance(ANDROID_KEYSTORE).apply { load(null) }
            ks.containsAlias(ALIAS_PREFIX + keyId)
        } catch (_: Exception) {
            !hardwareBacked
        }
    }

    private fun loadRecordAsMap(keyId: String): Map<String, Any?>? {
        val raw = prefs.getString(KEY_RECORDS_PREFIX + keyId, null) ?: return null
        val json = JSONObject(raw)
        return mapOf(
            "keyId" to json.getString("keyId"),
            "publicKeySpkiBase64" to json.getString("publicKeySpkiBase64"),
            "hardwareBacked" to json.getBoolean("hardwareBacked"),
            "securityLevel" to json.getString("securityLevel"),
            "createdAt" to json.getString("createdAt"),
            "biometricProtected" to json.optBoolean("biometricProtected", false),
            "attestationBase64" to null,
        )
    }

    private fun handleSignPayload(
        keyId: String,
        payloadBytes: ByteArray,
        promptTitle: String,
        promptSubtitle: String,
        requireBiometrics: Boolean,
        result: MethodChannel.Result,
    ) {
        val raw = prefs.getString(KEY_RECORDS_PREFIX + keyId, null)
        if (raw == null) {
            result.error("KEY_NOT_FOUND", "Signing key $keyId was not found", null)
            return
        }
        val json = JSONObject(raw)
        val softwareKeyB64 = if (json.has("softwarePrivateKeyBase64")) {
            json.getString("softwarePrivateKeyBase64")
        } else {
            null
        }

        if (softwareKeyB64 != null) {
            signWithSoftwareKey(
                softwareKeyB64 = softwareKeyB64,
                payloadBytes = payloadBytes,
                requireBiometrics = requireBiometrics,
                promptTitle = promptTitle,
                promptSubtitle = promptSubtitle,
                result = result,
            )
            return
        }

        try {
            val ks = KeyStore.getInstance(ANDROID_KEYSTORE).apply { load(null) }
            val privateKey = ks.getKey(ALIAS_PREFIX + keyId, null) as? PrivateKey
            if (privateKey == null) {
                result.error("KEY_NOT_FOUND", "Keystore entry missing for $keyId", null)
                return
            }

            val signature = Signature.getInstance("SHA256withECDSA")
            signature.initSign(privateKey)

            val biometricProtected = json.optBoolean("biometricProtected", false)
            val authCapability = canAuthenticateWithBiometricsOrCredential()
            val shouldPrompt = (biometricProtected || requireBiometrics) &&
                authCapability != AuthCapability.NONE

            if (!shouldPrompt) {
                signature.update(payloadBytes)
                result.success(signature.sign())
                return
            }

            showBiometricPromptForSignature(
                signature = signature,
                payloadBytes = payloadBytes,
                authCapability = authCapability,
                promptTitle = promptTitle,
                promptSubtitle = promptSubtitle,
                result = result,
            )
        } catch (e: KeyPermanentlyInvalidatedException) {
            result.error(
                "KEY_INVALIDATED",
                "Device biometrics changed; rotate your signing key in Settings.",
                e.message,
            )
        } catch (e: Exception) {
            result.error("SIGN_FAILED", e.message ?: "Signing failed", null)
        }
    }

    private fun signWithSoftwareKey(
        softwareKeyB64: String,
        payloadBytes: ByteArray,
        requireBiometrics: Boolean,
        promptTitle: String,
        promptSubtitle: String,
        result: MethodChannel.Result,
    ) {
        try {
            val keyBytes = Base64.decode(softwareKeyB64, Base64.NO_WRAP)
            val privateKey = KeyFactory.getInstance("EC")
                .generatePrivate(PKCS8EncodedKeySpec(keyBytes))
            val signature = Signature.getInstance("SHA256withECDSA").apply {
                initSign(privateKey)
            }
            val authCapability = canAuthenticateWithBiometricsOrCredential()
            if (requireBiometrics && authCapability != AuthCapability.NONE) {
                showBiometricPromptForSoftware(
                    signature = signature,
                    payloadBytes = payloadBytes,
                    authCapability = authCapability,
                    promptTitle = promptTitle,
                    promptSubtitle = promptSubtitle,
                    result = result,
                )
            } else {
                signature.update(payloadBytes)
                result.success(signature.sign())
            }
        } catch (e: Exception) {
            result.error("SIGN_FAILED", e.message ?: "Software signing failed", null)
        }
    }

    private fun showBiometricPromptForSignature(
        signature: Signature,
        payloadBytes: ByteArray,
        authCapability: AuthCapability,
        promptTitle: String,
        promptSubtitle: String,
        result: MethodChannel.Result,
    ) {
        val executor = ContextCompat.getMainExecutor(activity)
        var completed = false

        val prompt = BiometricPrompt(
            activity,
            executor,
            object : BiometricPrompt.AuthenticationCallback() {
                override fun onAuthenticationSucceeded(authResult: BiometricPrompt.AuthenticationResult) {
                    if (completed) return
                    completed = true
                    try {
                        val unlockedSignature = authResult.cryptoObject?.signature ?: signature
                        unlockedSignature.update(payloadBytes)
                        result.success(unlockedSignature.sign())
                    } catch (e: Exception) {
                        result.error("SIGN_FAILED", e.message ?: "Signing failed after auth", null)
                    }
                }

                override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                    if (completed) return
                    completed = true
                    val code = if (
                        errorCode == BiometricPrompt.ERROR_USER_CANCELED ||
                        errorCode == BiometricPrompt.ERROR_NEGATIVE_BUTTON ||
                        errorCode == BiometricPrompt.ERROR_CANCELED
                    ) {
                        "USER_CANCELED"
                    } else {
                        "BIOMETRIC_ERROR"
                    }
                    result.error(code, errString.toString(), errorCode)
                }
            },
        )

        val promptInfo = buildPromptInfo(authCapability, promptTitle, promptSubtitle)
        prompt.authenticate(promptInfo, BiometricPrompt.CryptoObject(signature))
    }

    private fun showBiometricPromptForSoftware(
        signature: Signature,
        payloadBytes: ByteArray,
        authCapability: AuthCapability,
        promptTitle: String,
        promptSubtitle: String,
        result: MethodChannel.Result,
    ) {
        val executor = ContextCompat.getMainExecutor(activity)
        var completed = false

        val prompt = BiometricPrompt(
            activity,
            executor,
            object : BiometricPrompt.AuthenticationCallback() {
                override fun onAuthenticationSucceeded(authResult: BiometricPrompt.AuthenticationResult) {
                    if (completed) return
                    completed = true
                    try {
                        signature.update(payloadBytes)
                        result.success(signature.sign())
                    } catch (e: Exception) {
                        result.error("SIGN_FAILED", e.message ?: "Software signing failed", null)
                    }
                }

                override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                    if (completed) return
                    completed = true
                    result.error("USER_CANCELED", errString.toString(), errorCode)
                }
            },
        )

        prompt.authenticate(buildPromptInfo(authCapability, promptTitle, promptSubtitle))
    }

    private fun buildPromptInfo(
        authCapability: AuthCapability,
        promptTitle: String,
        promptSubtitle: String,
    ): BiometricPrompt.PromptInfo {
        val builder = BiometricPrompt.PromptInfo.Builder()
            .setTitle(promptTitle)
            .setSubtitle(promptSubtitle)

        if (authCapability == AuthCapability.BIOMETRIC_OR_CREDENTIAL &&
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.R
        ) {
            builder.setAllowedAuthenticators(
                BiometricManager.Authenticators.BIOMETRIC_STRONG or
                    BiometricManager.Authenticators.DEVICE_CREDENTIAL
            )
        } else {
            builder.setAllowedAuthenticators(BiometricManager.Authenticators.BIOMETRIC_STRONG)
            builder.setNegativeButtonText("Cancel")
        }
        return builder.build()
    }
}
