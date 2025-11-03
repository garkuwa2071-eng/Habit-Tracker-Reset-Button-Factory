## Overview

This PR introduces two smart contracts that quantify the behavioral patterns of habit tracking: streak fragility and the motivation-to-setup-time paradox.

## What's Changed

### New Smart Contracts

#### 1. Streak Fragility Index (`streak-fragility-index.clar`)
A 252-line Clarity contract that models how a single missed day can collapse carefully built habit streaks.

**Key Features:**
- **Streak Tracking**: Records daily habit completions and maintains current/longest streaks
- **Fragility Scoring**: Mathematical model calculating vulnerability coefficients (0-1000 scale)
- **Break Analysis**: Comprehensive history of streak failures with recovery time tracking
- **Global Statistics**: Aggregated metrics including break rates and longest streaks across all users
- **Psychological Impact Modeling**: Quantifies the cost of breaking established habits

**Core Functions:**
- `start-streak()` - Initialize streak tracking for a user
- `log-completion(day)` - Record daily habit completion, automatically detecting streak continuations or breaks
- `update-recovery-time(break-id, recovery-days)` - Track recovery metrics after streak failures
- `get-user-streak(user)` - Retrieve comprehensive streak data
- `calculate-fragility(streak-length)` - Compute fragility score based on streak duration
- `get-global-stats()` - Access system-wide statistics and break rates

**Data Structures:**
- User streaks with current/longest/total completions/breaks
- Detailed break history per user
- Daily completion tracking
- Break counters and recovery metrics

#### 2. Motivation to Setup Time Ratio (`motivation-to-setup-time-ratio.clar`)
A 323-line Clarity contract that exposes the productivity paradox by measuring time spent planning versus executing.

**Key Features:**
- **Time Tracking**: Separates setup time from actual execution time (measured in minutes)
- **Ratio Calculation**: Computes setup-to-execution ratios (lower is better)
- **Productivity Scoring**: Measures efficiency as execution time / total time
- **Setup Breakdown**: Detailed categorization of setup activities (colors, layouts, configurations)
- **Milestone System**: Tracks achievements like 1:1 ratios and consecutive good sessions
- **Smart Interpretation**: Provides context for ratio values (Excellent/Good/Fair/Poor)

**Core Functions:**
- `initialize-user()` - Set up user tracking with initial state
- `log-session(setup-time, execution-time, session-type)` - Record complete work session with automatic ratio/productivity calculations
- `log-setup-breakdown(session-id, color-time, layout-time, config-time, other-time)` - Detailed breakdown of where setup time was spent
- `get-user-data(user)` - Retrieve cumulative statistics including best/worst ratios
- `calculate-ratio(setup-time, execution-time)` - Compute setup-to-execution percentage
- `calculate-productivity-score(setup-time, execution-time)` - Measure actual productivity
- `interpret-ratio(ratio)` - Human-readable interpretation of ratio values
- `get-global-stats()` - System-wide metrics across all users

**Data Structures:**
- User time data with totals, ratios, best/worst records
- Individual session records with timestamps and types
- Setup activity breakdowns
- Milestone tracking (1:1 ratio, healthy ratio, consecutive sessions)

### Contract Architecture

Both contracts follow clean design principles:
- **No Cross-Contract Dependencies**: Each operates independently
- **No Trait Usage**: Simple, self-contained implementations
- **Comprehensive Error Handling**: Specific error codes for different failure modes
- **Read-Only Functions**: Efficient data queries without state changes
- **Private Helper Functions**: Encapsulated internal logic
- **Validation Guards**: Input validation on all public functions

### Technical Details

**Validation Status:**
```
✔ 2 contracts checked
! 7 warnings detected (all related to unchecked data from external inputs - standard Clarity pattern)
```

**Line Counts:**
- `streak-fragility-index.clar`: 252 lines
- `motivation-to-setup-time-ratio.clar`: 323 lines
- Total: 575 lines of production Clarity code

**Error Codes:**
- Streak Contract: err-owner-only (u100), err-invalid-streak (u101), err-streak-not-found (u102), err-already-logged-today (u103), err-invalid-date (u104), err-negative-value (u105)
- Ratio Contract: err-owner-only (u200), err-invalid-time (u201), err-session-not-found (u202), err-user-not-found (u203), err-zero-division (u204), err-negative-value (u205)

## Use Cases

1. **Personal Habit Tracking**: Users can monitor their habit formation patterns with mathematical precision
2. **Behavioral Research**: Aggregate anonymous data for studying habit psychology
3. **Productivity Analysis**: Identify when planning becomes procrastination
4. **Gamification**: Create challenges based on streak fragility and productivity scores
5. **Accountability Systems**: Leverage blockchain permanence for public commitments

## Testing

Contracts have been validated with `clarinet check`:
- ✅ Syntax validation passed
- ✅ Type checking completed
- ✅ No critical errors
- ⚠️ Standard Clarity warnings for unchecked external data (expected behavior)

## Benefits

- **Transparency**: All habit data stored immutably on blockchain
- **Mathematical Rigor**: Quantifiable behavioral patterns
- **Historical Analysis**: Track trends over time
- **No Vendor Lock-in**: Data permanently accessible
- **Simple Integration**: Clean API for dApp developers

## Future Enhancements

Potential extensions (not in this PR):
- Habit categories and tagging
- Social features for accountability partners
- Statistical analysis tools
- Visualization interfaces
- Integration with habit tracker apps

## Related Documentation

See `README.md` for:
- Complete system overview
- Installation instructions
- Development guide
- API documentation
- License information
