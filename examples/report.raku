use Data::GroupBreaks;
my @keys = <backgammon backgammon chess backgammon chess chess>;
my $audit = audit-groups(@keys, :start-row(2));
say "{$audit.rows} rows, {$audit.groups} groups, {$audit.runs} runs";
for $audit.examples -> $item {
    say "row {$item.resumed} resumes row {$item.previous} after {$item.gap} intervening row(s)";
}
