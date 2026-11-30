# Planted bugs for EitherModule; run with `just mutate EitherModule`. See scripts/mutate.py.
#
# Each mutant is Mutant(name, file, old, new), where `old` occurs once in Sources/EitherModule/<file>
# (or `nth=` picks one), and mode="stmt" replaces whole statements rather than an expression.
# Every mutant must be caught; one that survives needs a test, or a note here saying why it is
# equivalent to the original.
#
# Known equivalent mutants (they survive by design): none.
#
# EitherModule.pins.json beside this file names the tests that caught each mutant; `just mutate`
# writes it, and it is committed. LIMIT, when set, is how many seconds a bundle may run under a
# mutant before it counts as caught (120 by default).
#
# Bugs that can't be planted, because no mutant of them compiles:
# - Swapped sides (a left built as a right, a map calling the other side's closure). Every
#   function is generic in both sides, so the only value of type `Left` in reach is the left one,
#   and the only closure that takes it is the left one. The tests pin each side anyway (the
#   `Either<Int, Int>` cases), so a rewrite that made the swap possible would be caught.
# - An Equatable that ignores the side, a Hash that drops it, or a Comparable that puts rights
#   first. All three conformances are synthesized, so there is no source to mutate; "A left and a
#   right holding equal values are not equal", "... are two members of a set" and "Every left
#   sorts before every right" pin what a hand-written one would have to keep.
# - A wrong id. Identifiable's id reads the one id each side has.
#
# What can go wrong in a generic body is an effect: a closure called more often than once. Each
# transform gets that mutant, and a test counting calls catches it.

TESTS = ["EitherModuleTests"]

E = "Either.swift"
D = "Either+CustomStringConvertible.swift"
F = "Either+Fold.swift"
M = "Either+Map.swift"
FM = "Either+FlatMap.swift"
C = "Either+Codable.swift"
S = "Either+SideOperators.swift"
SD = "Either+Sides.swift"
P = "PartitionedEithers.swift"


def twice(call, result):
    """A call made twice, the first result dropped: `call` again, in a closure returning `result`."""
    return f"{{ () throws(Failure) -> {result} in _ = try {call}; return try {call} }}()"


MUTANTS = [
    Mutant("leftvaluenil", E, "return value", "return nil", mode="stmt", nth=0),
    # The mutant before this one keeps leftValue's `return value` in its else branch, so
    # rightValue's is still the second.
    Mutant("rightvaluenil", E, "return value", "return nil", mode="stmt", nth=1),
    Mutant("leftdescriptionempty", D, "String(describing: value)", '""', nth=0),
    # As above: the left's `String(describing: value)` stays in the else branch.
    Mutant("rightdescriptionempty", D, "String(describing: value)", '""', nth=1),
    Mutant("eitherleftcalledtwice", F, "ifLeft(value)", twice("ifLeft(value)", "Value")),
    Mutant("eitherrightcalledtwice", F, "ifRight(value)", twice("ifRight(value)", "Value")),
    Mutant("bimapleftcalledtwice", M, "ifLeft(value)", twice("ifLeft(value)", "NewLeft")),
    Mutant("bimaprightcalledtwice", M, "ifRight(value)", twice("ifRight(value)", "NewRight")),
    Mutant("mapleftcalledtwice", M, "transform(value)", twice("transform(value)", "NewLeft"), nth=0),
    # The mutant before this one leaves three `transform(value)` in mapLeft (two in the closure,
    # one in the else branch), so mapRight's is the fourth.
    Mutant("maprightcalledtwice", M, "transform(value)", twice("transform(value)", "NewRight"), nth=3),
    Mutant("flatmapleftcalledtwice", FM, "transform(value)", twice("transform(value)", "Either<NewLeft, Right>"), nth=0),
    # As above: flatMapRight's `transform(value)` is the fourth.
    Mutant("flatmaprightcalledtwice", FM, "transform(value)", twice("transform(value)", "Either<Left, NewRight>"), nth=3),
    Mutant("leftneverdecodes", C, "self = .left(try Left(from: decoder))", "throw CancellationError()", mode="stmt"),
    Mutant("rightneverdecodes", C, "self = .right(try Right(from: decoder))", "throw CancellationError()", mode="stmt"),
    Mutant("lefteqnegated", S, "lhs.leftValue == rhs", "lhs.leftValue != rhs"),
    Mutant("lefteqrevnegated", S, "rhs.leftValue == lhs", "rhs.leftValue != lhs"),
    Mutant("lefteqignoresside", S, "lhs.leftValue != rhs", "lhs.rightValue == nil", nth=1),
    Mutant("righteqnegated", S, "lhs.rightValue == rhs", "lhs.rightValue != rhs"),
    Mutant("righteqrevnegated", S, "rhs.rightValue == lhs", "rhs.rightValue != lhs"),
    Mutant("rightneignoresside", S, "lhs.rightValue != rhs", "lhs.leftValue == nil", nth=1),
    Mutant("leftltinclusive", S, "lhs < Self.left(rhs)", "lhs <= Self.left(rhs)"),
    Mutant("leftgtinclusive", S, "lhs > Self.left(rhs)", "lhs >= Self.left(rhs)"),
    Mutant("rightltinclusive", S, "lhs < Either<Left, Right>.right(rhs)", "lhs <= Either<Left, Right>.right(rhs)"),
    Mutant("rightgtinclusive", S, "lhs > Either<Left, Right>.right(rhs)", "lhs >= Either<Left, Right>.right(rhs)"),
    Mutant("isleftfalse", SD, "return true", "return false", mode="stmt", nth=0),
    # As above: isLeft's `return true` stays in the else branch, so isRight's is the second.
    Mutant("isrightfalse", SD, "return true", "return false", mode="stmt", nth=1),
    Mutant("partitiondropslefts", P, "lefts.append(value)", "", mode="stmt"),
    Mutant("partitiondropsrights", P, "rights.append(value)", "", mode="stmt"),
]
