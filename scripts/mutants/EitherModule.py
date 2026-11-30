# Planted bugs for EitherModule; run with `just mutate EitherModule`. See scripts/mutate.py.
#
# Each mutant is Mutant(name, file, old, new), where `old` occurs once in Sources/EitherModule/<file>
# (or `nth=` picks one), and mode="stmt" replaces whole statements rather than an expression.
# Every mutant must be caught; one that survives needs a test, or a note here saying why it is
# equivalent to the original.
#
# Known equivalent mutants (they survive by design): none. The initializers have no mutant: the
# other case takes the other type, so swapping it doesn't compile. Nor do either(ifLeft:ifRight:),
# bimap, mapLeft, mapRight, flatMapLeft or flatMapRight: each is generic in the types it returns,
# so a body that compiles can only build the side it was given from that side's closure. Equatable and Hashable are synthesized, so
# they have no source to mutate, and Identifiable's id reads the one id each side has.

TESTS = ["EitherModuleTests"]

E = "Either.swift"
D = "Either+CustomStringConvertible.swift"

MUTANTS = [
    Mutant("leftvaluenil", E, "return value", "return nil", mode="stmt", nth=0),
    # The mutant before this one keeps leftValue's `return value` in its else branch, so
    # rightValue's is still the second.
    Mutant("rightvaluenil", E, "return value", "return nil", mode="stmt", nth=1),
    Mutant("leftdescriptionempty", D, "value.description", '""', nth=0),
    # The mutant before this one keeps the left's `value.description` in its else branch, so the
    # right's is still the second.
    Mutant("rightdescriptionempty", D, "value.description", '""', nth=1),
]
