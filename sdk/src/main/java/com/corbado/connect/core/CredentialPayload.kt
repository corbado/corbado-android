package com.corbado.connect.core

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonObject

/**
 * Adds `authenticatorAttachment` and `clientExtensionResults` from the raw Credential Manager
 * response (authenticationResponseJson / registrationResponseJson) to the credential JSON sent
 * to login-finish / append-finish, matching the web SDK's `PublicKeyCredential.toJSON()`.
 *
 * Both values are forwarded as reported by the credential provider and only when present with
 * the expected JSON type. Any parse problem leaves the credential unchanged, so login and append
 * never fail because of these optional fields.
 */
internal object CredentialPayload {
    private const val AUTHENTICATOR_ATTACHMENT = "authenticatorAttachment"
    private const val CLIENT_EXTENSION_RESULTS = "clientExtensionResults"

    private val json = Json { ignoreUnknownKeys = true }

    fun withClientOutputs(serializedCredential: String, rawResponseJson: String?): String {
        if (rawResponseJson.isNullOrBlank()) return serializedCredential

        return try {
            val raw = json.parseToJsonElement(rawResponseJson).jsonObject
            val attachment = (raw[AUTHENTICATOR_ATTACHMENT] as? JsonPrimitive)?.takeIf { it.isString }
            val extensions = raw[CLIENT_EXTENSION_RESULTS] as? JsonObject
            if (attachment == null && extensions == null) return serializedCredential

            val credential = json.parseToJsonElement(serializedCredential).jsonObject.toMutableMap()
            attachment?.let { credential[AUTHENTICATOR_ATTACHMENT] = it }
            extensions?.let { credential[CLIENT_EXTENSION_RESULTS] = it }
            JsonObject(credential).toString()
        } catch (e: Exception) {
            serializedCredential
        }
    }
}
