-- Vesper Chess engine regression tests
-- Install as a temporary Script under ServerScriptService in Roblox Studio.
-- Run in Studio, then inspect Output. This file does not change the game engine.
local engine = require(game:GetService("ServerScriptService"):WaitForChild("ChessRules"))

local passed, failed = 0, 0
local function test(name, fn)
	local ok, err = pcall(fn)
	if ok then
		passed += 1
		print("[PASS] " .. name)
	else
		failed += 1
		warn("[FAIL] " .. name .. ": " .. tostring(err))
	end
end

local function board(pieces)
	local b = {}
	for i = 1, 64 do b[i] = 0 end
	for square, piece in pairs(pieces) do b[square] = piece end
	return b
end

local function rights()
	return {[-10] = true, [-20] = true, [1] = true, [8] = true, [57] = true, [64] = true}
end

local function hasMove(moves, from, to, flag)
	for _, move in ipairs(moves) do
		if move.a == from and move.z == to and (flag == nil or move[flag] == true) then
			return move
		end
	end
	return nil
end

test("initial position has 20 legal moves", function()
	local b = engine.start()
	assert(#engine.legal(b, 1, engine.rights(), nil) == 20, "expected 20 white moves")
	assert(#engine.legal(b, -1, engine.rights(), nil) == 20, "expected 20 black moves")
end)

test("initial board has correct king and pawn squares", function()
	local b = engine.start()
	assert(b[5] == 6 and b[61] == -6, "kings must start on e1/e8")
	assert(b[13] == 1 and b[53] == -1, "e-pawns must start on e2/e7")
end)

test("double pawn move is generated and applied", function()
	local b = engine.start()
	local move = hasMove(engine.legal(b, 1, engine.rights(), nil), 13, 29, "double")
	assert(move, "e2-e4 double move missing")
	local nextBoard = engine.apply(b, move)
	assert(nextBoard[13] == 0 and nextBoard[29] == 1, "e-pawn did not reach e4")
end)

test("en passant capture is generated and removes captured pawn", function()
	local b = board({[5] = 6, [61] = -6, [37] = 1, [36] = -1})
	local move = hasMove(engine.legal(b, 1, rights(), 44), 37, 44, "ep")
	assert(move, "e5xd6 en passant missing")
	local nextBoard = engine.apply(b, move)
	assert(nextBoard[44] == 1 and nextBoard[36] == 0, "en passant board update incorrect")
end)

test("kingside castling is generated and moves rook", function()
	local b = board({[5] = 6, [8] = 4, [61] = -6})
	local move = hasMove(engine.legal(b, 1, rights(), nil), 5, 7, "rook")
	assert(move, "white kingside castle missing")
	local nextBoard = engine.apply(b, move)
	assert(nextBoard[7] == 6 and nextBoard[6] == 4 and nextBoard[8] == 0, "castling pieces not placed correctly")
end)

test("castling through an attacked square is forbidden", function()
	local b = board({[5] = 6, [8] = 4, [61] = -6, [62] = -4})
	assert(not hasMove(engine.legal(b, 1, rights(), nil), 5, 7), "castling through f1 should be illegal")
end)

test("promotion applies a queen by default", function()
	local b = board({[5] = 6, [61] = -6, [49] = 1})
	local move = hasMove(engine.legal(b, 1, rights(), nil), 49, 57)
	assert(move, "a7-a8 promotion move missing")
	local nextBoard = engine.apply(b, move)
	assert(nextBoard[57] == 5, "promotion should default to a queen")
end)

test("pinned piece cannot expose its king", function()
	local b = board({[5] = 6, [13] = 4, [61] = -6, [53] = -4})
	assert(not hasMove(engine.legal(b, 1, rights(), nil), 13, 14), "pinned rook must not move off the e-file")
end)

test("checkmate position has no legal moves and is check", function()
	local b = board({[64] = -6, [55] = 5, [46] = 6})
	assert(engine.check(b, -1), "black should be in check")
	assert(#engine.legal(b, -1, rights(), nil) == 0, "checkmated king must have no legal moves")
end)

test("stalemate position has no legal moves and is not check", function()
	local b = board({[64] = -6, [54] = 5, [46] = 6})
	assert(not engine.check(b, -1), "black should not be in check")
	assert(#engine.legal(b, -1, rights(), nil) == 0, "stalemated king must have no legal moves")
end)

test("all four promotion choices are applied correctly", function()
	local expected = {[2] = 2, [3] = 3, [4] = 4, [5] = 5}
	for choice, pieceCode in pairs(expected) do
		local b = board({[5] = 6, [61] = -6, [49] = 1})
		local move = hasMove(engine.legal(b, 1, rights(), nil), 49, 57)
		assert(move, "promotion move missing for choice " .. choice)
		move.promo = choice
		local nextBoard = engine.apply(b, move)
		assert(nextBoard[57] == pieceCode, "wrong promoted piece for choice " .. choice)
	end
end)

print(string.format("Vesper Chess engine tests: %d passed, %d failed", passed, failed))
assert(failed == 0, "Vesper Chess engine regression tests failed")
