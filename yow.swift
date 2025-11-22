#!/usr/bin/env swift
/*
 * yow.swift
 *
 * Print a quotation from Zippy the Pinhead.
 * Converted from C to Swift
 *
 * Original by Qux <Kaufman-David@Yale> March 6, 1986
 * Swift conversion November 2025
 *
 * This file is in the public domain because the original was published
 * with no copyright notice before the US signed the Bern Convention.
 */

import Foundation

let bufferSize = 80
let separator: UInt8 = 0  // '\0'
let yowFileName = "yow.lines"
let avgLen = 40  // average length of a quotation

class YowReader {
    var fileHandle: FileHandle
    var fileLength: UInt64 = 0
    var headerLength: UInt64 = 0

    init(filePath: String) throws {
        guard let handle = FileHandle(forReadingAtPath: filePath) else {
            throw NSError(domain: "yow", code: 1,
                         userInfo: [NSLocalizedDescriptionKey: "Cannot open file: \(filePath)"])
        }
        self.fileHandle = handle
    }

    deinit {
        try? fileHandle.close()
    }

    func setup() throws {
        // Find first separator to skip header
        var c: UInt8 = 0

        while true {
            guard let data = try? fileHandle.read(upToCount: 1), data.count > 0 else {
                throw NSError(domain: "yow", code: 2,
                             userInfo: [NSLocalizedDescriptionKey: "file contains no separators"])
            }
            c = data[0]
            if c == separator {
                break
            }
        }

        headerLength = fileHandle.offsetInFile
        if headerLength > avgLen {
            headerLength -= UInt64(avgLen)  // allow the first quotation to appear
        }

        // Get total file length
        try fileHandle.seek(toOffset: 0)
        if let endOffset = try? fileHandle.seekToEnd() {
            fileLength = endOffset - headerLength
        } else {
            throw NSError(domain: "yow", code: 1,
                         userInfo: [NSLocalizedDescriptionKey: "Cannot seek to end of file"])
        }
    }

    func printRandomQuote() throws {
        // Go to random position
        let offset = UInt64.random(in: 0..<fileLength) + headerLength
        try fileHandle.seek(toOffset: offset)

        // Read until separator
        while true {
            guard let data = try? fileHandle.read(upToCount: 1), data.count > 0 else {
                // Hit EOF, recurse
                try printRandomQuote()
                return
            }
            if data[0] == separator {
                break
            }
        }

        // Skip leading whitespace
        var c: UInt8 = 0
        while true {
            guard let data = try? fileHandle.read(upToCount: 1), data.count > 0 else {
                // Hit EOF, recurse
                try printRandomQuote()
                return
            }
            c = data[0]
            if !isWhitespace(c) {
                break
            }
        }

        // Read quotation into buffer
        var buffer = Data()
        buffer.append(c)

        while true {
            guard let data = try? fileHandle.read(upToCount: 1), data.count > 0 else {
                break  // EOF
            }
            let byte = data[0]
            if byte == separator {
                break
            }
            buffer.append(byte)
        }

        // Print the quotation
        if let quotation = String(data: buffer, encoding: .utf8) {
            print(quotation)
        } else {
            // Try with ASCII if UTF-8 fails
            if let quotation = String(data: buffer, encoding: .ascii) {
                print(quotation)
            }
        }
    }

    private func isWhitespace(_ c: UInt8) -> Bool {
        return c == 32 || c == 9 || c == 10 || c == 13  // space, tab, newline, carriage return
    }
}

func findYowFile() -> String {
    let arguments = CommandLine.arguments

    // Check for -f flag
    if arguments.count > 2 && arguments[1] == "-f" {
        return arguments[2]
    }

    // Try to find the file in the executable's directory
    if let executablePath = ProcessInfo.processInfo.environment["_"] {
        let url = URL(fileURLWithPath: executablePath)
        let directory = url.deletingLastPathComponent().path
        return "\(directory)/\(yowFileName)"
    }

    // Default to current directory
    return "./\(yowFileName)"
}

func main() {
    let filePath = findYowFile()

    do {
        let reader = try YowReader(filePath: filePath)
        try reader.setup()
        try reader.printRandomQuote()
    } catch {
        fputs("yow: \(error.localizedDescription)\n", stderr)
        exit(1)
    }
}

main()
