# Vesper Chess V4 — draw, promotion and AI regression checklist

Branch: `vesper-chess-v4-hardening`

## Automated engine coverage

Run `tests/VesperChess_EngineTests.server.lua` in Roblox Studio with the current `ChessRules` ModuleScript in ServerScriptService.

Additional promotion cases are included in the test harness:
- Knight promotion (piece code 2)
- Bishop promotion (piece code 3)
- Rook promotion (piece code 4)
- Queen promotion (piece code 5)

## Draw-rule audit

### Online/server matches
The server currently tracks a position key containing:
- Side to move
- En-passant target
- All 64 board squares
- All six castling-right flags

The initial position is counted once, and a position is declared a threefold draw on its third occurrence. The half-move counter is reset by pawn moves and captures; 100 half-moves trigger the fifty-move draw. Checkmate and stalemate are checked before those automatic draws.

Known gap: insufficient-material draws are not implemented. Also, the en-passant field is included even when no legal en-passant capture exists; this can make repetition detection stricter than the formal chess position-equivalence rule in rare positions.

### Offline games
The local result handler currently ends games on checkmate or stalemate. It does not track threefold repetition or the fifty-move rule. The offline Draw button is an agreement flow, not automatic draw adjudication.

## AI audit and manual acceptance tests

The bot AI is implemented in the VesperChess LocalScript, not exposed as a callable function from the ChessRules module. The eight levels use search depths 1, 1, 2, 2, 3, 3, 3, and 4 with alpha-beta pruning.

Run each case in Studio for every difficulty:
1. **Free queen:** when the bot can capture an undefended queen, it should normally take it.
2. **Avoid hanging queen:** the bot should not leave its queen en prise without a compensating tactic.
3. **Mate in one:** when available, the bot should choose a checkmating move.
4. **Escape mate:** when in check, the bot must choose a legal evasion if one exists.
5. **Promotion:** if a pawn reaches the last rank, the bot should promote; current engine application defaults to a queen.
6. **Castling:** the bot may castle only when legal and should not castle through check.
7. **En passant:** the bot should recognize a legal en-passant capture when tactically useful.
8. **Responsiveness:** levels 7–8 should not freeze the UI for an unreasonable time.

## Important security note

The server's `finishBot` handler previously replayed a client-submitted legal move list and awarded completion if the final position had no legal moves. It did not prove that the server-generated bot actually played the opposing side. This was a trust-boundary weakness.

**Mitigation now committed in the active `Matches` server script:** the handler no longer grants bot progress or calls `recordGame` from client-submitted history. An earlier matching edit landed in the disabled legacy `Bootstrap` script; commit `72f4f20` applies the mitigation to the enabled `Matches` script. It returns `BOT_RESULT_UNVERIFIED` until bot turns and match completion are server-authoritative. This closes the forged-history reward path, but bot-match daily progress/rewards are temporarily withheld. The actual offline chess game and local checkmate/stalemate display remain client-side and unchanged.

**Proper follow-up:** implement server-owned bot match state and server-generated bot turns, then restore rewards only after the server validates the complete match.

## What is not claimed

These checks are not a substitute for executing the Roblox Studio test harness and the manual AI scenarios. No Studio runtime result is claimed by this document.
