# Writes the document openapi-generator generates the SDK from, out of openapi.json, the API's
# document. Each step sets aside what the SDK doesn't offer or XipSignClient sends on every request,
# or what the generated code would read more narrowly than the API answers, and refuses a document
# whose shape the step doesn't know, so that a change there is looked at before the SDK is
# generated. openapi.json itself is what the specs read the SDK's requests against.

def operations(f): .paths |= map_values(map_values(if type == "object" then f else . end));

# Each $ref a value holds.
def refs: [.. | objects | ."$ref"? | strings];

# The references a list of references leads to, the ones themselves among them.
def reachable($document):
  {seen: [], todo: .}
  | until(.todo == [];
      .todo[0] as $ref
      | .todo |= .[1:]
      | if (.seen | index($ref)) != null then .
        else .seen += [$ref] | .todo += ($document | getpath($ref | ltrimstr("#/") | split("/")) | refs)
        end)
  | .seen;

# The schema a reference names.
def named($document): . as $ref | $document | getpath($ref | ltrimstr("#/") | split("/"));

# The SDK takes one credential, an org's API key or the access token of an app a person connected,
# which XipSignClient sends on every request as a bearer token. Every operation takes one of the two,
# the key where it names neither. The document's security is set aside, so that no call takes a
# credential of its own.
[{"bearerAuth": []}] as $key
| [{"appToken": []}] as $token
| if (.components.securitySchemes | keys) != ["appToken", "bearerAuth"]
    or [.components.securitySchemes[] | {type, scheme} | select(. != {"type": "http", "scheme": "bearer"})] != []
    or .security != $key
    or [.paths[][] | objects | select(has("security") and .security != $key and .security != $token)] != []
  then error("openapi.json's security isn't an API key or a connected app's access token, each as a bearer token, on every operation: see what the SDK should offer before generating it")
  else . end
| del(.components.securitySchemes, .security)
| operations(del(.security))

# XipSignClient names ApiVersion.api in Xip-Version on every request, so no call takes a version of
# its own.
| .info.version as $version
| if (.components.parameters.XipVersion | .name != "Xip-Version" or .in != "header" or (.required // false) or .schema.enum != [$version]) then
    error("openapi.json's Xip-Version isn't an optional header taking \($version) alone: see how the SDK should offer a choice of versions before generating it")
  else . end
| operations(if has("parameters") then .parameters |= map(select(. != {"$ref": "#/components/parameters/XipVersion"})) else . end)
| del(.components.parameters.XipVersion)
| if [.. | objects | select(.name? == "Xip-Version" or ."$ref"? == "#/components/parameters/XipVersion")] != [] then
    error("openapi.json names Xip-Version somewhere other than its parameter XipVersion: see how the SDK should send it before generating it")
  else . end

# Every call sits in one class, XipSignAPI, from which templates/client-calls.mustache writes
# XipSignClient's calls.
| del(.tags)
| operations(.tags = ["XipSign"])

# The webhooks are XipSign's requests to your server, which the generator would make into methods
# that post an event to the API. The body they carry stays typed, as WebhookEvent, what
# verifyWebhook answers. Its data is the envelope as Envelope has it, member for member, so the event
# names Envelope there: an event's envelope and a call's are one type. An event of one recipient's
# turn has a schema of its own, which is WebhookEvent's but for its type and for recipient_id, the
# recipient it is about, beside the envelope's members in its data. WebhookEvent reads those events
# too, its type a string, so Envelope takes recipient_id, a member no answer of a call holds.
| "#/components/schemas/WebhookEvent" as $event
| .components.schemas.WebhookEvent as $envelopeEvent
| .components.schemas.Envelope as $envelope
| ([.webhooks[][] | .requestBody.content["application/json"].schema."$ref"] | unique) as $carried
| if ($carried | index($event)) == null then
    error("none of openapi.json's webhooks carries WebhookEvent: see which bodies the SDK should type before generating it")
  else . end
| if $envelopeEvent.properties.data != $envelope then
    error("WebhookEvent's data isn't the Envelope schema, member for member: see how the SDK should type an event before generating it")
  else . end
| . as $document
| [$carried[] | select(. != $event) | named($document)] as $turns
| if [$turns[] | select(
      (.properties | del(.type, .data)) != ($envelopeEvent.properties | del(.type, .data))
      or (.required | sort) != ($envelopeEvent.required | sort)
      or (.properties.data.properties.recipient_id.type != "string")
      or ((.properties.data.required // []) | index("recipient_id")) == null
      or (.properties.data | del(.properties.recipient_id) | .required -= ["recipient_id"]) != $envelope)] != []
    or ([$turns[].properties.data.properties.recipient_id] | unique | length) > 1
  then error("a webhook's body in openapi.json is neither WebhookEvent nor an event of a recipient's turn: see how the SDK should type it before generating it")
  else . end
| del(.webhooks)
| .components.schemas.WebhookEvent.properties.data = {"$ref": "#/components/schemas/Envelope"}
| if ($turns | length) > 0 then
    .components.schemas.Envelope.properties.recipient_id = $turns[0].properties.data.properties.recipient_id
      + {description: "The recipient a recipient.signed, recipient.approved or recipient.handed_off event is about: nil in every other event and in an answer of a call."}
  else . end

# Every answer is JSON, none is a redirect, and a call with no body to read has 204 as its one
# success, which XipSignPlainRequestBuilder takes alone: the generated calls read nothing else as an
# answer.
| if [.paths[][] | objects | .responses[] | select(has("content")) | .content | keys[] | select(. != "application/json")] != []
    or [.paths[][] | objects | .responses | keys[] | select(startswith("3"))] != []
  then error("openapi.json answers a media type other than JSON, or a redirect: see how the SDK should read it before generating it")
  else . end
| if [.paths[][] | objects | .responses | to_entries[]
      | select((.key | startswith("2")) and (.value | has("content")) == (.key == "204"))] != []
    or [.paths[][] | objects | .responses | keys | map(select(startswith("2"))) | select(index("204") != null and length > 1)] != []
  then error("openapi.json answers a call with no body by a status other than 204, a 204 with a body, or a 204 beside another success: see what XipSignPlainRequestBuilder should take as a success before generating it")
  else . end

# A date-time a call takes in its query would be written by Swift's Date in a form of its own: none
# is taken, and the step refuses one, so that how it is written is looked at first.
| if [.paths[][] | objects | .parameters[]? | select(.in? == "query" and .schema.format? == "date-time")] != [] then
    error("an operation of openapi.json takes a date-time in its query: see how the SDK should write it before generating it")
  else . end

# What no call of the SDK and no webhook body leads to goes, so that no type is written for it and
# the steps below read only what the SDK holds.
| . as $document
| (((.paths | refs) + [$event]) | reachable($document)) as $used
| .components |= with_entries(
    .key as $section
    | .value |= with_entries(select("#/components/\($section)/\(.key)" as $ref | $used | index($ref) != null)))

# A request body is JSON by a reference to one of the schemas, and no schema is both sent and
# answered, so that each step below knows a schema as the one or the other.
| . as $document
| [.paths[][] | objects | select(has("requestBody")) | .requestBody] as $bodies
| if [$bodies[] | select((.content | keys) != ["application/json"] or (.content["application/json"].schema | keys) != ["$ref"])] != [] then
    error("a request body in openapi.json isn't JSON by a reference to one of its schemas: see how the SDK should write it before generating it")
  else . end
| [[$bodies[].content["application/json"].schema."$ref"] | reachable($document)[]] as $sent
| [((([.paths[][] | objects | .responses[]] | refs) + [$event]) | reachable($document))[]] as $answered
| if [$sent[] | select(. as $ref | $answered | index($ref) != null)] != [] then
    error("a schema of openapi.json is both sent and answered: see how the SDK should read and write it before generating it")
  else . end

# A request's member that may be null would be written by the generator as one left out when it is
# nil: no request member may be null, and the step refuses one, so that how it is sent is looked at.
| if [$sent[] | named($document) | .. | objects
      | select(((.anyOf? // []) | any(.type? == "null")) or ((.type? | type) == "array"))] != []
  then error("a request member of openapi.json may be null: see how the SDK should send null before generating it")
  else . end

# A field an envelope is sent with is one of the kinds its schema lists, each of the same members it
# requires, and of some it doesn't: the value a text field and a checkbox take, a text and a tick,
# the checkbox that says whether a field shows, and the label an attachment asks for its file by. The
# generator would write the choice as an enum of types tried in turn on reading, which kinds of one
# shape all match: they become one shape, its kind one of theirs, its value any JSON value and each
# other member optional, which the API checks against the kind.
| ["document", "height", "kind", "page", "recipient", "width", "x", "y"] as $members
| .components.schemas.CreateEnvelope.properties.fields.items as $items
| [$items.oneOf[]?] as $kinds
| if ($items | keys) != ["oneOf"]
    or [$kinds[] | select(.type != "object" or .additionalProperties != false or (.required | sort) != $members
        or .properties.kind != {"type": "string", "const": .properties.kind.const} or (.properties.kind.const | type) != "string")] != []
    or ([$kinds[].properties.kind.const] | unique | length) != ($kinds | length)
    or ([$kinds[].properties | del(.kind, .value) | to_entries[]] | group_by(.key) | any(([.[].value] | unique | length) != 1))
    or ([$kinds[] | .properties | keys - $members] | add | unique) != ["label", "shown_when", "value"]
  then error("openapi.json's fields aren't kinds of one shape, a value, shown_when and a label: see how the SDK should write them before generating it")
  else . end
| .components.schemas.CreateEnvelope.properties.fields.items = {
    type: "object",
    properties: (([$kinds[].properties] | add) | .kind = {type: "string", enum: [$kinds[].properties.kind.const]} | .value = {}),
    required: $kinds[0].required,
    additionalProperties: false
  }

# An entry a connected app signs with is a text for a field or a tick for a checkbox, each naming the
# field it fills: the two become one shape, a field and, as its kind takes, text or checked, which the
# API checks against the field.
| .components.schemas.SignSigningRequest.properties.fields.items as $entries
| [$entries.anyOf[]?] as $choices
| if ($entries | keys) != ["anyOf"]
    or [$choices[] | select(.type != "object" or .additionalProperties != false or (.required | sort) != (.properties | keys))] != []
    or ([$choices[] | .properties | keys] | sort) != [["checked", "field"], ["field", "text"]]
    or ([$choices[].properties.field] | unique | length) != 1
  then error("openapi.json's entries of a signing aren't a field with a text or a tick: see how the SDK should write them before generating it")
  else . end
| .components.schemas.SignSigningRequest.properties.fields.items = {
    type: "object",
    properties: ([$choices[].properties] | add),
    required: ["field"],
    additionalProperties: false
  }

# What a field a connected app reads was filled with is one of five shapes, told apart by its kind, and
# a kind added later has members of its own. The generator would write an enum that tries each shape
# in turn, whatever the kind says, and reads none of another kind. So the SDK writes the type itself,
# in XipSignFilledValue.swift, which .openapi-generator-ignore keeps the generator from writing: each of
# the five kinds is read by its own members alone, and any other with the members it came with. The
# step refuses a document whose shapes aren't the ones that file reads. What is left here of the
# schema names the type of the one member that is an object, a mark's signer.
| .components.schemas.SigningRequest.properties.filled.items.properties.value as $value
| [$value.oneOf[]?] as $shapes
| if ($value | keys) != ["oneOf"]
    or ($shapes | length) != 5
    or [$shapes[] | select(.type != "object" or .additionalProperties != false or (.required | sort) != (.properties | keys)
        or .properties.kind != {"type": "string", "const": .properties.kind.const} or (.properties.kind.const | type) != "string")] != []
    or ([$shapes[] | {(.properties.kind.const): (.properties | del(.kind) | map_values(.type))}] | add) != {
      "checkbox": {"checked": "boolean"},
      "day": {"day": "string"},
      "file": {"name": "string"},
      "mark": {"mark_sha256": "string", "signer": "object"},
      "text": {"text": "string"}
    }
    or [$shapes[].properties.signer // empty | [.required, (.properties | map_values(.type))]] != [[["name"], {"name": "string"}]]
  then error("openapi.json's filled values aren't the shapes XipSignFilledValue.swift reads: see how the SDK should read them before generating it")
  else . end
| .components.schemas.SigningRequest.properties.filled.items.properties.value = {
    type: "object",
    properties: {kind: {type: "string"}, signer: ($shapes[].properties.signer // empty)},
    required: ["kind"]
  }

# A day with no time would be typed by the generator as a Date, an instant, which the reader of a time
# reads no bare day into. The one day the answers hold is a filled value's, which
# XipSignFilledValue.swift reads as the text it is written as: the step refuses any other.
| if [.components.schemas | .. | objects | select(.format? == "date")] != [] then
    error("openapi.json holds a day with no time in a schema the generator writes: see how the SDK should read it before generating it")
  else . end

# What is left of a oneOf or an anyOf says a member may be null.
| if [.components.schemas | .. | objects | select(has("allOf") or has("oneOf"))] != []
    or [.components.schemas | .. | objects | select(has("anyOf")) | select((.anyOf | length) != 2 or .anyOf[1] != {"type": "null"})] != []
  then error("openapi.json's schemas hold a choice of shapes this filter doesn't know: see how the SDK should read it before generating it")
  else . end

# A member that may be null and that its schema requires is one Swift's own decoding of the model reads
# as nil where an answer leaves it out. Each schema that holds one is marked, so that
# templates/required-nullable-members.mustache writes its model a reader of its own: null is nil, and
# an answer that leaves the member out can't be read.
| .components.schemas |= walk(
    if type == "object" and (.properties? | type) == "object"
       and any((.required? // [])[]? as $name | .properties[$name]? | objects;
         any(.anyOf[]?; . == {"type": "null"}) or ((.type? | type) == "array" and any(.type[]; . == "null")))
    then . + {"x-xipsign-required-nullable": true}
    else . end)

# An address an answer holds is its own credential, which reads or opens what it names with no key:
# SealedCopyDownload's url reads the sealed copy, SigningSession's embed_url opens the signing page
# as its signer, DraftCreated's prepare_url opens the draft and a signing request's document's link
# reads that document. XipSignPrinted.swift has the four types print it as *, so the step refuses a
# document whose answers hold an address anywhere else.
| [.components.schemas | to_entries[]
    | select("#/components/schemas/\(.key)" as $ref | $answered | index($ref) != null)
    | .key as $name
    | .value | paths(objects | .format? == "uri") | "\($name).\(map(tostring) | join("."))"]
  as $addresses
| if ($addresses | sort) != ["DraftCreated.properties.prepare_url.anyOf.0", "SealedCopyDownload.properties.url", "SigningRequest.properties.documents.items.properties.link.properties.url", "SigningSession.properties.embed_url.anyOf.0"] then
    error("openapi.json's answers hold an address other than the sealed copy's, the signing session's, the draft's and a signing request's document's: see which are credentials before generating it")
  else . end

# An answer may gain a value of a set within its version, which the SDK reads rather than refuses:
# each enum and const under the answered schemas is set aside, and its value is read as the string it
# is, and each answered schema is opened, as the document's Additions rule allows an answer to gain.
| if [.components.schemas | .. | objects | select((.enum? | type) == "array" or has("const")) | select(.type != "string")] != [] then
    error("an enum or a const under openapi.json's schemas isn't on a string: see how the SDK should read it before generating it")
  else . end
| .components.schemas |= with_entries(
    if "#/components/schemas/\(.key)" as $ref | $answered | index($ref) != null then
      .value |= walk(
        if type == "object" and .type? == "string" then del(.enum, .const) else . end
        | if type == "object" and .additionalProperties? == false then del(.additionalProperties) else . end)
    else . end)

# The generator would name each event's case with its dot spelled out, as recipientPeriodSigned, so
# each is given the name of its words: recipient.handed_off is recipientHandedOff.
| .components.schemas.CreateWebhook.properties.events.items |= (. + {"x-enum-varnames": (.enum | map(
    [splits("[._]")] | .[0] + (.[1:] | map((.[:1] | ascii_upcase) + .[1:]) | join(""))))})

# The generator drops the description of a nullable member and keeps that of the schema inside it,
# so the description moves in. A nullable member is one the document writes as anyOf a schema and
# null.
| .components.schemas |= walk(
    if type == "object" and has("description") and (.anyOf? | type == "array")
    then .description as $text | .anyOf[0] += {description: $text} | del(.description)
    else . end)

# An integer the document lets pass 32 bits, such as a sealed copy's size in bytes, is marked int64,
# so that the generator types it as 64 bits on every platform.
| walk(
    if type == "object"
       and (.type? == "integer" or ((.type? | type) == "array" and (.type | index("integer")) != null))
       and (.maximum // 9007199254740991) > 2147483647 and (has("format") | not)
    then .format = "int64"
    else . end)

# The generated code would check each value against the document's patterns, lengths, ranges and list
# sizes in words of its own, where the API answers a request in words a person reads. Each goes, after
# the step above has read the maximums, from requests and answers alike, and the API checks what it is
# sent. A member of the same name, whose value is a schema, stays.
| walk(
    if type == "object" then
      with_entries(select(
        ((.key | IN("pattern", "minLength", "maxLength", "minimum", "maximum", "exclusiveMinimum", "exclusiveMaximum", "minItems", "maxItems"))
          and (.value | type) != "object") | not))
    else . end)
