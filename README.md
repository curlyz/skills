# MQL5 Development Environment

Complete MQL5 development environment with specialized AI agents, comprehensive documentation, and production-ready templates.

## 📁 Structure

```
.
├── .claude/
│   ├── agents/          # Specialized MQL5 development agents (7 agents)
│   ├── skills/          # MQL5 skill with documentation and templates
│   └── commands/        # CLI commands for MQL5 development
├── *.sh                 # Utility scripts
└── *.md                # Documentation
```

## 🤖 Agents

### Tier 1 - Core Development (3 agents)
- **mql5-ea-developer** - Expert Advisor development specialist
- **mql5-indicator-developer** - Custom indicator development specialist
- **mql5-code-reviewer** - MQL5 code quality and security review

### Tier 2 - Testing & Diagnostics (4 agents)
- **mql5-debugger** - Systematic debugging specialist
- **mql5-strategy-tester** - Backtesting and optimization specialist
- **mql5-template-generator** - Code scaffolding specialist
- **mql5-log-analyzer** - Log parsing and diagnostic specialist

## 📚 Documentation

Comprehensive MQL5 reference documentation in `.claude/skills/mql5/`:
- Language fundamentals and syntax
- Trading functions and best practices
- Indicator development guide
- Error handling patterns
- Performance optimization

## 🎨 Templates

Production-ready templates in `.claude/skills/mql5/assets/templates/`:
- **expert_advisor.mq5** - Full EA with trade management
- **custom_indicator.mq5** - Indicator with buffers
- **script.mq5** - One-time execution script
- **service.mq5** - Background service

All templates include:
- ✅ Comprehensive error handling
- ✅ Detailed logging and monitoring
- ✅ Resource management
- ✅ Production-safe patterns

## 🚀 Getting Started

### Using Agents

Agents will be automatically delegated based on task descriptions:

```
"Create a moving average crossover EA"
→ Uses mql5-ea-developer agent

"Review my latest trading bot code"
→ Uses mql5-code-reviewer agent

"Debug this indicator calculation error"
→ Uses mql5-debugger agent
```

### Manual Agent Invocation

```
"Use the mql5-ea-developer agent to implement this strategy"
"Have the mql5-strategy-tester agent configure a backtest"
```

## 📝 Best Practices

1. **Always use agents** for MQL5 development tasks
2. **Review code** with mql5-code-reviewer after changes
3. **Test thoroughly** with Strategy Tester before live trading
4. **Monitor logs** with mql5-log-analyzer when debugging
5. **Optimize parameters** using mql5-strategy-tester

## 🔧 Development Workflow

```
1. Use mql5-template-generator → Create initial code
2. Use mql5-ea-developer → Implement trading logic
3. Use mql5-code-reviewer → Review for quality
4. Use mql5-strategy-tester → Backtest and optimize
5. Use mql5-debugger → Fix any issues
6. Use mql5-log-analyzer → Analyze production logs
```

## 📖 Resources

- [MQL5 Reference](https://www.mql5.com/en/docs) - Official documentation
- [MQL5 Community](https://www.mql5.com/en/forum) - Community forums
- [CodeBase](https://www.mql5.com/en/code) - Free code examples

## 🏗️ Project Status

✅ **Phase 1 Complete** (Current)
- 7 specialized agents created
- Complete documentation
- Enhanced templates with logging
- Log analyzer agent

🚧 **Phase 2** (Next)
- CLI commands for common tasks
- Utility scripts for validation
- Project template generator

## 📄 License

Your project-specific license applies to the code you create. MQL5 agents and documentation are provided as development tools.

---

**Last Updated:** 2025-02-01
