# Data::GroupBreaks

A supplier sends invoice lines grouped by order. Your exporter writes a subtotal whenever the order ID changes. If order 104 appears again three pages later, the exporter will silently print a second subtotal for it. This module catches that fault in one pass without requiring alphabetical or numeric sort order.

It answers a narrower question than a duplicate check. The sequence `Z Z A A C` is fine. The sequence `Z A Z` contains one unexpected return. A report can be out of alphabetical order and still be safe to subtotal.

## Install

```sh
zef install Data::GroupBreaks
```

Requires Raku 6.d. No third-party runtime dependencies.

## Preflight a report

```raku
use Data::GroupBreaks;

my @orders = <104 104 219 104 104>;
my $audit = audit-groups(@orders, :start-row(2), :limit(3));
say $audit.breaks;                    # 1
say $audit.examples[0].previous;      # 3
say $audit.examples[0].resumed;       # 5
say $audit.examples[0].gap;           # 1
```

The header takes the first row. Order 104 occupies rows 2 and 3, disappears for one record, then resumes at row 5. The second line of the resumed order is part of the same run, so it does not add another break.

## Try the command-line check

Run from a source checkout. The checker reads a single key per line from standard input, with no heading. It prints at most five examples and returns status 1 for a split group or 0 for contiguous input.

```sh
printf 'west\nwest\neast\n' | raku -Ilib examples/check.raku
printf 'west\neast\nwest\n' | raku -Ilib examples/check.raku
```

For CSV, parse the file with a CSV reader first. Pass the extracted column as an iterable of strings. Quoted multiline fields mean that logical row numbers can differ from physical line numbers. Keep the parser's location information if you need physical offsets.

## Choose the right grouping key

A club combines attendance sheets from [backgammon practice](https://boardgammon.com/) and [chess lessons](https://boardgammon.com/chess/). A chronological activity feed can legitimately alternate between them. A printable report with one section per activity cannot. Run `raku -Ilib examples/report.raku` to inspect the six invented rows before generating the sections.

```text
6 rows, 2 groups, 4 runs
row 5 resumes row 3 after 1 intervening row(s)
row 6 resumes row 4 after 1 intervening row(s)
```

For a report with one section per session instead, audit the session ID. For independent exports, start a fresh audit per file. For pages from the same export, concatenate their key streams before checking. A fresh audit at each page boundary can miss a returning group.

## Interface and guarantees

`audit-groups($keys, :limit(10), :start-row(1))` returns an Audit.

| Field or method | Meaning |
| --- | --- |
| rows | Total records consumed |
| groups | Distinct string keys |
| runs | Contiguous stretches, including the first occurrence of each group |
| breaks | Runs minus groups, even when examples are capped |
| contiguous | True when there are no returning groups |
| examples | First returns in input order, limited by the caller |

Each Break contains first, previous and resumed row numbers. The gap is the number of intervening records. The returned examples omit key values so an operator can report positions without logging customer IDs.

Empty strings are valid keys. Leading zeros, case and whitespace matter. Raku uses its normal string equality. Reject blanks upstream if they stand for unknown identifiers. Non-string or undefined keys stop processing with a row number. The starting row must be positive. A limit of zero suppresses examples while preserving counts.

The module consumes a lazy sequence once. It keeps two positions per distinct key plus the bounded list of examples. For a file with millions of distinct keys, budget for the key maps even when the sample limit is zero. If every key is unique, this approach cannot provide constant memory.

## Verify

```sh
raku -Ilib t/audit.rakutest
```

Tests cover empty input, arbitrary group order, repeated returns, exact identifiers, invalid parameters, row offsets, sample limits and a lazy 10,000-record input.

MIT licensed.
