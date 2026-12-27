#if (os(macOS) || os(Linux)) && !DEBUG
    extension Allocations {
        struct Sink: Encoder, SingleValueEncodingContainer, UnkeyedEncodingContainer {
            struct Keyed<Key: CodingKey>: KeyedEncodingContainerProtocol {
                var codingPath: [any CodingKey] { [] }
                mutating func encodeNil(forKey _: Key) {}
                mutating func encode<T: Encodable>(_: T, forKey _: Key) {}
                mutating func nestedContainer<Nested: CodingKey>(
                    keyedBy _: Nested.Type,
                    forKey _: Key
                ) -> KeyedEncodingContainer<Nested> {
                    KeyedEncodingContainer(Keyed<Nested>())
                }
                mutating func nestedUnkeyedContainer(forKey _: Key) -> any UnkeyedEncodingContainer { Sink() }
                mutating func superEncoder() -> any Encoder { Sink() }
                mutating func superEncoder(forKey _: Key) -> any Encoder { Sink() }
            }

            var codingPath: [any CodingKey] { [] }
            var userInfo: [CodingUserInfoKey: Any] { [:] }
            var count: Swift.Int { 0 }

            func container<Key: CodingKey>(keyedBy _: Key.Type) -> KeyedEncodingContainer<Key> {
                KeyedEncodingContainer(Keyed<Key>())
            }
            func unkeyedContainer() -> any UnkeyedEncodingContainer { self }
            func singleValueContainer() -> any SingleValueEncodingContainer { self }

            mutating func encodeNil() {}
            mutating func encode(_: Swift.Bool) {}
            mutating func encode(_: Swift.String) {}
            mutating func encode(_: Swift.Double) {}
            mutating func encode(_: Swift.Float) {}
            mutating func encode(_: Swift.Int) {}
            mutating func encode(_: Swift.Int8) {}
            mutating func encode(_: Swift.Int16) {}
            mutating func encode(_: Swift.Int32) {}
            mutating func encode(_: Swift.Int64) {}
            mutating func encode(_: Swift.UInt) {}
            mutating func encode(_: Swift.UInt8) {}
            mutating func encode(_: Swift.UInt16) {}
            mutating func encode(_: Swift.UInt32) {}
            mutating func encode(_: Swift.UInt64) {}
            mutating func encode<T: Encodable>(_: T) {}
            mutating func nestedContainer<Nested: CodingKey>(keyedBy _: Nested.Type) -> KeyedEncodingContainer<Nested> {
                KeyedEncodingContainer(Keyed<Nested>())
            }
            mutating func nestedUnkeyedContainer() -> any UnkeyedEncodingContainer { self }
            mutating func superEncoder() -> any Encoder { self }
        }

        final class Fields: Sendable {
            let numbers: [Swift.String: Swift.Double]
            let texts: [Swift.String: Swift.String]

            init(numbers: [Swift.String: Swift.Double], texts: [Swift.String: Swift.String]) {
                self.numbers = numbers
                self.texts = texts
            }
        }

        struct Source: Decoder, SingleValueDecodingContainer {
            enum Refusal: Swift.Error { case unsupported }

            struct Keyed<Key: CodingKey>: KeyedDecodingContainerProtocol {
                let fields: Fields
                let key: Swift.String

                var codingPath: [any CodingKey] { [] }
                var allKeys: [Key] { fields.texts[key].flatMap(Key.init(stringValue:)).map { [$0] } ?? [] }
                func contains(_: Key) -> Swift.Bool { true }
                func decodeNil(forKey _: Key) -> Swift.Bool { false }
                func decode<T: Decodable>(_: T.Type, forKey key: Key) throws -> T {
                    try T(from: Source(fields: fields, key: key.stringValue))
                }
                func nestedContainer<Nested: CodingKey>(
                    keyedBy _: Nested.Type,
                    forKey key: Key
                ) -> KeyedDecodingContainer<Nested> {
                    KeyedDecodingContainer(Keyed<Nested>(fields: fields, key: key.stringValue))
                }
                func nestedUnkeyedContainer(forKey _: Key) throws(Refusal) -> any UnkeyedDecodingContainer {
                    throw .unsupported
                }
                func superDecoder() -> any Decoder { Source(fields: fields, key: key) }
                func superDecoder(forKey key: Key) -> any Decoder { Source(fields: fields, key: key.stringValue) }
            }

            let fields: Fields
            var key: Swift.String = ""

            var codingPath: [any CodingKey] { [] }
            var userInfo: [CodingUserInfoKey: Any] { [:] }

            func container<Key: CodingKey>(keyedBy _: Key.Type) -> KeyedDecodingContainer<Key> {
                KeyedDecodingContainer(Keyed<Key>(fields: fields, key: key))
            }
            func unkeyedContainer() throws(Refusal) -> any UnkeyedDecodingContainer { throw .unsupported }
            func singleValueContainer() -> any SingleValueDecodingContainer { self }

            func decodeNil() -> Swift.Bool { false }
            func decode(_: Swift.String.Type) throws(Refusal) -> Swift.String {
                guard let text = fields.texts[key] else { throw .unsupported }
                return text
            }
            func decode(_: Swift.Double.Type) throws(Refusal) -> Swift.Double {
                guard let number = fields.numbers[key] else { throw .unsupported }
                return number
            }
            func decode(_: Swift.Bool.Type) throws(Refusal) -> Swift.Bool { throw .unsupported }
            func decode(_: Swift.Float.Type) throws(Refusal) -> Swift.Float { throw .unsupported }
            func decode(_: Swift.Int.Type) throws(Refusal) -> Swift.Int { throw .unsupported }
            func decode(_: Swift.Int8.Type) throws(Refusal) -> Swift.Int8 { throw .unsupported }
            func decode(_: Swift.Int16.Type) throws(Refusal) -> Swift.Int16 { throw .unsupported }
            func decode(_: Swift.Int32.Type) throws(Refusal) -> Swift.Int32 { throw .unsupported }
            func decode(_: Swift.Int64.Type) throws(Refusal) -> Swift.Int64 { throw .unsupported }
            func decode(_: Swift.UInt.Type) throws(Refusal) -> Swift.UInt { throw .unsupported }
            func decode(_: Swift.UInt8.Type) throws(Refusal) -> Swift.UInt8 { throw .unsupported }
            func decode(_: Swift.UInt16.Type) throws(Refusal) -> Swift.UInt16 { throw .unsupported }
            func decode(_: Swift.UInt32.Type) throws(Refusal) -> Swift.UInt32 { throw .unsupported }
            func decode(_: Swift.UInt64.Type) throws(Refusal) -> Swift.UInt64 { throw .unsupported }
            func decode<T: Decodable>(_: T.Type) throws -> T { try T(from: self) }
        }
    }
#endif
