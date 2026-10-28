"""Finite automaton -> regular grammar (right-linear) for AquaLight.

The automaton is read from a text file, converted to a regular grammar and both
are printed. The automaton can also be used to test words.
"""
import argparse
import string
from pathlib import Path

EPSILON = "ε"


def expand_class(label):
    """'[a-c_]' -> ['a', 'b', 'c', '_']; any other label is a single symbol."""
    if not (len(label) > 2 and label[0] == "[" and label[-1] == "]"):
        return [label]
    body, chars, i = label[1:-1], [], 0
    while i < len(body):
        if i + 2 < len(body) and body[i + 1] == "-":
            chars.extend(chr(c) for c in range(ord(body[i]), ord(body[i + 2]) + 1))
            i += 3
        else:
            chars.append(body[i])
            i += 1
    return chars


def char_class(chars):
    """['a', 'b', 'c', '_'] -> '[a-c_]' (used only to print shorter)."""
    chars = sorted(chars)
    if len(chars) == 1:
        return chars[0]
    parts, i = [], 0
    while i < len(chars):
        j = i
        while j + 1 < len(chars) and ord(chars[j + 1]) == ord(chars[j]) + 1:
            j += 1
        if j - i >= 2:
            parts.append(f"{chars[i]}-{chars[j]}")
        else:
            parts.extend(chars[i:j + 1])
        i = j + 1
    return "[" + "".join(parts) + "]"


class FiniteAutomaton:
    def __init__(self, states, initial, finals, transitions):
        self.states = list(states)
        self.initial = initial
        self.finals = set(finals)
        self.transitions = transitions  # {(state, symbol): {next states}}
        self.alphabet = sorted({symbol for (_, symbol) in transitions})
        known = set(self.states)
        if initial not in known or not self.finals <= known:
            raise ValueError("initial or final state is not in the set of states")
        for (p, _), targets in transitions.items():
            if p not in known or not targets <= known:
                raise ValueError("a transition uses an unknown state")

    @classmethod
    def from_file(cls, path):
        """File format:  states: q0 q1 / initial: q0 / final: q1 / q0 [a-z] q1"""
        states, initial, finals, transitions = [], None, [], {}
        for raw in Path(path).read_text(encoding="utf-8").splitlines():
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            if line.startswith("states:"):
                states = line[len("states:"):].split()
            elif line.startswith("initial:"):
                initial = line[len("initial:"):].strip()
            elif line.startswith("final:"):
                finals = line[len("final:"):].split()
            else:
                source, label, target = line.split()
                for symbol in expand_class(label):
                    transitions.setdefault((source, symbol), set()).add(target)
        return cls(states, initial, finals, transitions)

    def accepts(self, word):
        current = {self.initial}
        for symbol in word:
            current = {q for p in current for q in self.transitions.get((p, symbol), ())}
            if not current:
                return False
        return bool(current & self.finals)

    def __str__(self):
        grouped = {}  # (source, target) -> symbols
        for (p, symbol), targets in self.transitions.items():
            for q in targets:
                grouped.setdefault((p, q), set()).add(symbol)
        lines = [f"Q  = {{{', '.join(self.states)}}}",
                 f"Σ  = {char_class(self.alphabet)}",
                 f"q0 = {self.initial}  (initial state)",
                 f"F  = {{{', '.join(sorted(self.finals))}}}",
                 "δ:"]
        for (p, q), symbols in grouped.items():
            lines.append(f"   δ({p}, {char_class(symbols)}) = {q}")
        return "\n".join(lines)


class RegularGrammar:
    """Right-linear grammar. A production is (terminal, next nonterminal or None)."""

    def __init__(self, nonterminals, terminals, productions, start):
        self.nonterminals = nonterminals
        self.terminals = terminals
        self.productions = productions  # {nonterminal: [(terminal, next or None)]}
        self.start = start

    def __str__(self):
        lines = [f"N = {{{', '.join(self.nonterminals)}}}",
                 f"Σ = {char_class(self.terminals)}",
                 f"S = {self.start}  (start symbol)",
                 "P:"]
        for nonterminal in self.nonterminals:
            groups = {}  # next -> terminals (several terminals are printed as a class)
            for terminal, nxt in self.productions[nonterminal]:
                groups.setdefault(nxt, set()).add(terminal)
            alternatives = []
            for nxt, terminals in groups.items():
                if EPSILON in terminals:
                    alternatives.append(EPSILON)
                else:
                    text = char_class(terminals)
                    alternatives.append(text if nxt is None else f"{text} {nxt}")
            lines.append(f"   {nonterminal} -> " + " | ".join(alternatives))
        return "\n".join(lines)


def nonterminal_names(fa):
    """The initial state becomes S, the others become A, B, C, ..."""
    letters = [c for c in string.ascii_uppercase if c != "S"]
    names = {fa.initial: "S"}
    for letter, state in zip(letters, (s for s in fa.states if s != fa.initial)):
        names[state] = letter
    return names


def fa_to_rg(fa):
    """Transformation FA -> RG.

    1. every state becomes a nonterminal, the initial state becomes the start symbol;
    2. for every transition δ(p, a) = q add the production  p -> a q;
    3. if q is a final state, also add  p -> a;
    4. if the initial state is final, the empty word is accepted: add  S' -> ε,
       where the new start symbol S' has the productions of S (so that the start
       symbol never appears on a right-hand side).
    """
    names = nonterminal_names(fa)
    productions = {names[state]: [] for state in fa.states}
    for (p, symbol), targets in fa.transitions.items():
        for q in sorted(targets):
            productions[names[p]].append((symbol, names[q]))
            if q in fa.finals:
                productions[names[p]].append((symbol, None))

    start = names[fa.initial]
    nonterminals = [names[s] for s in fa.states]
    if fa.initial in fa.finals:
        productions["S'"] = list(productions[start]) + [(EPSILON, None)]
        nonterminals.insert(0, "S'")
        start = "S'"
    return RegularGrammar(nonterminals, fa.alphabet, productions, start)


def main():
    parser = argparse.ArgumentParser(description="Finite automaton -> regular grammar")
    parser.add_argument("fa_file", help="file with the finite automaton")
    parser.add_argument("-w", "--words", nargs="*", default=[],
                        help="words to test with the automaton")
    args = parser.parse_args()

    fa = FiniteAutomaton.from_file(args.fa_file)
    print("Finite automaton\n" + str(fa) + "\n")
    print("Regular grammar\n" + str(fa_to_rg(fa)))
    for word in args.words:
        print(f"{word!r}: {'accepted' if fa.accepts(word) else 'rejected'}")


if __name__ == "__main__":
    main()