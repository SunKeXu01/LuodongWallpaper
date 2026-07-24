import CommonCrypto
import CryptoKit
import Foundation

enum TimelineURLDecryptor {
    static func decrypt(_ url: URL, provider: String) -> URL {
        guard !provider.isEmpty,
              var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return url
        }

        let originalPath = components.path
        let pathURL = URL(fileURLWithPath: originalPath)
        let fileExtension = pathURL.pathExtension
        let stem = pathURL.deletingPathExtension().lastPathComponent
        guard stem.count >= 32 else { return url }

        let encryptedPrefix = String(stem.prefix(32))
        let suffix = String(stem.dropFirst(32))
        guard let encryptedData = Data(hexString: encryptedPrefix) else { return url }

        let repeatedProvider = String(repeating: provider, count: 16)
        let key = String(repeatedProvider.suffix(16))
        let keyData = Data(key.utf8)
        let md5Hex = md5HexString(keyData)
        let ivStart = md5Hex.index(md5Hex.startIndex, offsetBy: 8)
        let ivEnd = md5Hex.index(ivStart, offsetBy: 16)
        let ivData = Data(md5Hex[ivStart ..< ivEnd].utf8)

        guard let decryptedData = aesCBCDecrypt(
            encryptedData,
            key: keyData,
            iv: ivData
        ) else {
            return url
        }

        let unpadded = decryptedData.prefix { $0 != 0 }
        guard let decryptedPrefix = String(data: unpadded, encoding: .utf8),
              !decryptedPrefix.isEmpty else {
            return url
        }

        let decryptedFilename = fileExtension.isEmpty
            ? decryptedPrefix + suffix
            : decryptedPrefix + suffix + "." + fileExtension
        let parentPath = pathURL.deletingLastPathComponent().path
        components.path = URL(fileURLWithPath: parentPath)
            .appendingPathComponent(decryptedFilename)
            .path
        return components.url ?? url
    }

    private static func aesCBCDecrypt(
        _ data: Data,
        key: Data,
        iv: Data
    ) -> Data? {
        var output = Data(count: data.count + kCCBlockSizeAES128)
        let outputCapacity = output.count
        var outputLength = 0

        let status = output.withUnsafeMutableBytes { outputBytes in
            data.withUnsafeBytes { inputBytes in
                key.withUnsafeBytes { keyBytes in
                    iv.withUnsafeBytes { ivBytes in
                        CCCrypt(
                            CCOperation(kCCDecrypt),
                            CCAlgorithm(kCCAlgorithmAES),
                            CCOptions(0),
                            keyBytes.baseAddress,
                            key.count,
                            ivBytes.baseAddress,
                            inputBytes.baseAddress,
                            data.count,
                            outputBytes.baseAddress,
                            outputCapacity,
                            &outputLength
                        )
                    }
                }
            }
        }

        guard status == kCCSuccess else { return nil }
        output.removeSubrange(outputLength ..< output.count)
        return output
    }

    private static func md5HexString(_ data: Data) -> String {
        let digest = Insecure.MD5.hash(data: data)
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}

private extension Data {
    init?(hexString: String) {
        guard hexString.count.isMultiple(of: 2) else { return nil }
        var data = Data(capacity: hexString.count / 2)
        var index = hexString.startIndex
        while index < hexString.endIndex {
            let nextIndex = hexString.index(index, offsetBy: 2)
            guard let byte = UInt8(hexString[index ..< nextIndex], radix: 16) else {
                return nil
            }
            data.append(byte)
            index = nextIndex
        }
        self = data
    }
}
