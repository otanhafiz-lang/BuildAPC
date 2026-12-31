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
The separate **Local** two-player mode still ends on checkmate or stalemate and does not track threefold repetition or the fifty-move rule. Its Draw button is an agreement flow. **Bot** mode is no longer client-authoritative: it uses the server-owned state and draw checks described below.

## AI audit and manual acceptance tests

The eight target ratings are now passed into the shared `ChessRules.choose` engine. The server owns each bot match's board, side to move, castling rights, en-passant target, half-move counter and repetition map. The server validates every human move, generates the bot reply itself, and sends both authoritative moves to the client.

Bot games now use the server's legal-move, checkmate/stalemate, threefold-repetition and fifty-move checks. Bot completion rewards are issued by the server only; the client no longer submits a move history to claim a result. The daily bot counter is capped at three rewarded completions.

Manual Studio acceptance tests:
1. Start a bot game at each of the eight target ratings; verify the selected level is retained.
2. Send an illegal move or a move out of turn from a test client; the server must ignore it.
3. Play a legal human move; verify the server responds with one legal bot move and both clients' boards remain synchronized.
4. Verify all four promotion choices for the human; bot promotion defaults to queen.
5. Verify checkmate and stalemate end the match once and award no more than one completion.
6. Verify threefold repetition and the fifty-move rule end the bot match as draws.
7. Resign, agree to a draw, leave the game, and reset; verify match state is cleaned up and no duplicate rewards are issued.
8. Test levels 7–8 for server responsiveness under a normal Roblox server load.

## Important security note

The previous client-submitted `finishBot` history path was unsafe because legal replay could not prove that the bot had actually played the opposing turns. The old reward handler was disabled in active `Matches` in commit `72f4f20`. The new server-owned bot lifecycle replaces that temporary mitigation. A client cannot grant itself bot rewards by submitting an invented move list.

## What is not claimed

These checks are not a substitute for executing the Roblox Studio test harness and the manual AI scenarios. No Studio runtime result is claimed by this document.
