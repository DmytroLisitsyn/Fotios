//
//  Copyright (C) 2022 Dmytro Lisitsyn
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy
//  of this software and associated documentation files (the "Software"), to deal
//  in the Software without restriction, including without limitation the rights
//  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//  copies of the Software, and to permit persons to whom the Software is
//  furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in all
//  copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
//  SOFTWARE.
//

import Foundation

public struct JSON: CustomStringConvertible {

    public var raw: Any?

    public var number: NSNumber? {
        return raw as? NSNumber
    }
    
    public var bool: Bool? {
        return number?.boolValue
    }
    
    public var boolValue: Bool {
        return bool ?? false
    }
    
    public var int: Int? {
        return number?.intValue
    }
    
    public var intValue: Int {
        return int ?? 0
    }
    
    public var float: Float? {
        return number?.floatValue
    }
    
    public var floatValue: Float {
        return float ?? 0
    }
    
    public var double: Double? {
        return number?.doubleValue
    }
    
    public var doubleValue: Double {
        return double ?? 0
    }
    
    public var string: String? {
        return raw as? String
    }
    
    public var stringValue: String {
        return string ?? ""
    }
    
    public var url: URL? {
        if let string = string {
            return URL(string: string)
        } else {
            return nil
        }
    }
    
    public var dictionary: [String: Any]? {
        return raw as? [String: Any]
    }
    
    public var dictionaryValue: [String: Any] {
        return dictionary ?? [:]
    }
    
    public var array: [Any]? {
        return raw as? [Any]
    }
    
    public var arrayValue: [Any] {
        return array ?? []
    }
    
    public func map<T>(_ transform: (JSON) throws -> T) rethrows -> T? {
        if let raw = raw {
            return try transform(JSON(raw))
        } else {
            return nil
        }
    }
    
    public func map<T>(_ transform: (JSON) throws -> T) rethrows -> [T] {
        return try arrayValue.map({ try transform(JSON($0)) })
    }

    public func toData() -> Data? {
        if let raw = raw, JSONSerialization.isValidJSONObject([raw]) {
            return try? JSONSerialization.data(withJSONObject: raw, options: .fragmentsAllowed)
        } else {
            return nil
        }
    }

    public func toString() -> String? {
        if let data = toData(), let jsonString = String(data: data, encoding: .utf8) {
            return jsonString
        } else {
            return nil
        }
    }

    public var description: String {
        if let jsonString = toString() {
            return jsonString
        } else if let raw = raw as? CustomStringConvertible {
            return raw.description
        } else {
            return "\(raw as Any)"
        }
    }

    public init() {
        self.raw = nil
    }

    /// - Important: Wraps a value without parsing. Use ``fromData(_:)`` to initialize JSON from bytes.
    public init(_ raw: Any?) {
        self.raw = raw
    }

    @available(*, deprecated, renamed: "fromData(_:)")
    public init(_ data: Data?) {
        self = .fromData(data)
    }

    public subscript(_ key: String) -> JSON {
        get {
            if let raw = raw, type(of: raw) is NSDictionary.Type {
                return JSON((raw as! NSDictionary).object(forKey: key))
            } else if let raw = raw as? [String: Any] {
                return JSON(raw[key])
            } else {
                return JSON()
            }
        }
        set {
            var modified = dictionaryValue
            // Release the stored dictionary so `modified` is uniquely referenced and mutated in place.
            raw = nil
            modified[key] = newValue.raw
            raw = modified
        }
    }

    public static func fromData(_ data: Data?) -> JSON {
        if let data = data, let value = try? JSONSerialization.jsonObject(with: data, options: .fragmentsAllowed) {
            return JSON(value)
        } else {
            return JSON()
        }
    }

    public static func fromString(_ string: String?, encoding: String.Encoding = .utf8) -> JSON {
        return .fromData(string?.data(using: encoding))
    }

}
