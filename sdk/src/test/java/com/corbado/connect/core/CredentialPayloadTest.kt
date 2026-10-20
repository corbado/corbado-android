package com.corbado.connect.core

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.boolean
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class CredentialPayloadTest {
    private val assertion = Json.encodeToString(
        AuthenticateResponse.serializer(),
        AuthenticateResponse(
            id = "AQI",
            rawId = "AQI",
            type = "public-key",
            response = AuthenticateResponse.AssertionResponse(
                clientDataJSON = "Aw",
                authenticatorData = "BA",
                signature = "BQ",
                userHandle = "_-8"
            )
        )
    )

    private fun parse(value: String): JsonObject = Json.parseToJsonElement(value).jsonObject

    @Test
    fun addsAttachmentAndExtensionResultsFromRawResponse() {
        val raw = """
            {"id":"AQI","rawId":"AQI","type":"public-key","authenticatorAttachment":"cross-platform",
             "response":{"clientDataJSON":"Aw","authenticatorData":"BA","signature":"BQ","userHandle":"_-8"},
             "clientExtensionResults":{"credProps":{"rk":true},"prf":{"enabled":true}}}
        """.trimIndent()

        val result = parse(CredentialPayload.withClientOutputs(assertion, raw))

        assertEquals("cross-platform", result["authenticatorAttachment"]!!.jsonPrimitive.content)
        val extensions = result["clientExtensionResults"]!!.jsonObject
        assertTrue(extensions["credProps"]!!.jsonObject["rk"]!!.jsonPrimitive.boolean)
        assertTrue(extensions["prf"]!!.jsonObject["enabled"]!!.jsonPrimitive.boolean)
        // The credential itself is unchanged.
        val expected = parse(assertion)
        expected.forEach { (key, value) -> assertEquals(value, result[key]) }
        assertEquals(expected.keys + setOf("authenticatorAttachment", "clientExtensionResults"), result.keys)
    }

    @Test
    fun forwardsEmptyExtensionResults() {
        val raw = """{"id":"AQI","authenticatorAttachment":"platform","clientExtensionResults":{}}"""

        val result = parse(CredentialPayload.withClientOutputs(assertion, raw))

        assertEquals("platform", result["authenticatorAttachment"]!!.jsonPrimitive.content)
        assertEquals(JsonObject(emptyMap()), result["clientExtensionResults"])
    }

    @Test
    fun keepsCredentialUnchangedWhenRawResponseHasNeitherField() {
        val raw = """{"id":"AQI","rawId":"AQI","type":"public-key","response":{}}"""

        assertEquals(assertion, CredentialPayload.withClientOutputs(assertion, raw))
        assertEquals(assertion, CredentialPayload.withClientOutputs(assertion, null))
        assertEquals(assertion, CredentialPayload.withClientOutputs(assertion, ""))
    }

    @Test
    fun ignoresFieldsWithUnexpectedTypes() {
        val raw = """{"authenticatorAttachment":null,"clientExtensionResults":"invalid"}"""
        assertEquals(assertion, CredentialPayload.withClientOutputs(assertion, raw))

        val numeric = parse(CredentialPayload.withClientOutputs(assertion, """{"authenticatorAttachment":1,"clientExtensionResults":{}}"""))
        assertFalse(numeric.containsKey("authenticatorAttachment"))
        assertTrue(numeric.containsKey("clientExtensionResults"))
    }

    @Test
    fun keepsCredentialUnchangedWhenRawResponseIsNotJson() {
        assertEquals(assertion, CredentialPayload.withClientOutputs(assertion, "not json"))
        assertEquals(assertion, CredentialPayload.withClientOutputs(assertion, "[1,2]"))
    }
}
