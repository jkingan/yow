# yow - Zippy the Pinhead Quote Generator

I want to read my new poem about pork brains and outer space...

## Description

A command-line program that prints random quotations from Zippy the Pinhead. Available in both C and Swift versions.

## Building and Running

### C Version

```bash
make
./yow
```

Or specify a custom quotes file:
```bash
./yow -f /path/to/quotes.lines
```

### Swift Version

Build and run with Swift Package Manager:
```bash
swift build
.build/debug/yow
```

Or run directly:
```bash
swift yow.swift
```

Or make it executable:
```bash
chmod +x yow.swift
./yow.swift
```

With custom quotes file:
```bash
./yow.swift -f /path/to/quotes.lines
```

## File Format

The quotes file (`yow.lines`) contains quotations separated by null bytes (`\0`). The program randomly selects and prints one quotation each time it's run.
