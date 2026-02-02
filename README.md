# MQL5 Plugin for Claude Code

Comprehensive MQL5 development reference and templates for MetaTrader 5 automated trading.

## Features

- **Expert Advisors (EAs)**: Automated trading robots
- **Custom Indicators**: Technical analysis tools
- **Scripts**: Single-execution actions
- **Services**: Background programs
- **Trading Patterns**: Position management, trailing stops, signal detection
- **Best Practices**: Risk management, error handling, code organization

## Installation

### Install from Marketplace

```bash
claude plugin install mql5
```

### Install from Local Directory

```bash
claude --plugin-dir /path/to/mql5-plugin
```

### Manual Installation

1. Clone or download this repository
2. Copy to your plugins directory:
   ```bash
   cp -r mql5-plugin ~/.claude/plugins/
   ```
3. Restart Claude Code

## Usage

The MQL5 skill activates automatically when:

- Working with `.mq5` or `.mqh` files
- Creating Expert Advisors or trading robots
- Developing custom technical indicators
- Writing trading automation scripts
- Asked about MetaTrader 5 platform development
- Need MQL5 function/class reference
- Debugging MQL5 code
- Optimizing trading strategies

## Quick Start

### Choose Program Type

| Need | Program Type | Key Events |
|------|-------------|------------|
| Automated trading | Expert Advisor | OnTick, OnTimer, OnTrade |
| Technical analysis | Custom Indicator | OnCalculate |
| One-time action | Script | OnStart |
| Background monitoring | Service | OnStart |

### Basic Trading Pattern

```mql5
#include <Trade/Trade.mqh>

CTrade trade;

// Open position
trade.Buy(0.1, Symbol());  // 0.1 lots

// Error handling
if(!trade.Buy(lots, symbol)) {
    Print("Buy failed: ", GetLastError());
}
```

## Documentation Structure

```
mql5-plugin/
├── .claude-plugin/
│   └── plugin.json          # Plugin manifest
├── skills/
│   ├── SKILL.md             # Main skill (102 lines, progressive disclosure)
│   ├── references/
│   │   ├── patterns.md      # Common patterns & best practices
│   │   ├── trading/         # Orders, positions, CTrade (20 files)
│   │   ├── history/         # Trade history (11 files)
│   │   ├── advanced/        # OpenCL, ONNX, databases (18 files)
│   │   ├── basics/          # Arrays, strings (4 files)
│   │   ├── charts/          # Chart operations (2 files)
│   │   ├── files/           # File operations
│   │   └── graphics/        # Graphics
│   ├── assets/
│   │   └── templates/       # Code templates
│   └── scripts/             # Utility scripts
└── README.md
```

## Key Concepts

### Progressive Disclosure

The skill follows progressive disclosure principles:
- **SKILL.md**: Quick start and navigation (102 lines)
- **references/patterns.md**: Common patterns loaded on-demand
- **references/domains/**: Detailed documentation by topic

### Trading Classes

Always prefer Standard Library trading classes:

```mql5
#include <Trade/Trade.mqh>

CTrade trade;
trade.SetExpertMagicNumber(12345);
```

### Risk Management

Calculate lot size based on risk percentage:

```mql5
input double RiskPercent = 1.0;  // 1% risk per trade

double CalculateLotSize(double stopLossPoints) {
    double accountBalance = AccountInfoDouble(ACCOUNT_BALANCE);
    double riskAmount = accountBalance * RiskPercent / 100;
    // ... calculation logic
}
```

## Resources

### Code Templates

Ready-to-use templates in `skills/assets/templates/`:
- **expert_advisor.mq5** - Full EA with trade management
- **custom_indicator.mq5** - Indicator with buffers
- **script.mq5** - Script template
- **service.mq5** - Service template

### External Resources

- [MQL5 Reference](https://www.mql5.com/en/docs) - Official documentation
- [MQL5 Community](https://www.mql5.com/en/forum) - Community forums
- [CodeBase](https://www.mql5.com/en/code) - Free code examples
- [Articles](https://www.mql5.com/en/articles) - Tutorials and guides

## Development

### Testing Locally

```bash
claude --plugin-dir ./mql5-plugin
```

### Building for Distribution

The plugin is ready to distribute. Ensure:

1. `plugin.json` has correct version and metadata
2. All skill files are in `skills/` directory
3. README.md includes installation instructions
4. Test with `--plugin-dir` before distributing

### Creating a Marketplace

Follow the [Claude Code marketplace guide](https://code.claude.com/docs/en/plugins/create-marketplace) to set up your own marketplace for distribution.

## Version History

### 1.0.0 (2025-02-02)
- Initial release
- 58 reference files organized by domain
- Progressive disclosure architecture
- Common patterns and best practices
- Code templates for all program types

## License

MIT License - See LICENSE file for details

## Contributing

Contributions welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Add reference files or templates
4. Submit a pull request

## Author

DM Nguyen

## Support

For issues or questions:
- GitHub Issues: [Create an issue](https://github.com/dm-nguyen/mql5-plugin/issues)
- MQL5 Community: https://www.mql5.com/en/forum
