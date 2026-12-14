import Foundation
import Testing
@testable import EventSource

struct UTF8LineParserTests {
    @Test
    func stripsTheLeadingBOMEvenAcrossChunks() async {
        let parser = UTF8LineParser()
        await #expect(parser.append(Data([0xEF])).isEmpty)
        await #expect(parser.append(Data([0xBB])).isEmpty)
        await #expect(parser.append(Data([0xBF]) + Data("data: first\r\n\r\n".utf8)) == ["data: first", ""])
    }

    @Test
    func preservesBOMAfterAnInvalidLeadingByte() async {
        let parser = UTF8LineParser()
        let input = Data([0xFF]) + Data("\u{FEFF}data: value\n".utf8)
        await #expect(parser.append(input) == ["\u{FFFD}\u{FEFF}data: value"])
    }

    @Test
    func preservesBOMsInEventDataAndIgnoresOneOnTheNextStream() async {
        let parser = UTF8LineParser()
        await #expect(parser.append(Data("data: \u{FEFF}value\n".utf8)) == ["data: \u{FEFF}value"])
        await parser.closeAndReset()
        await #expect(parser.append(Data("\u{FEFF}\u{FEFF}data: next\n".utf8)) == ["\u{FEFF}data: next"])
    }
}
