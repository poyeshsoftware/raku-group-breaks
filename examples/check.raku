use Data::GroupBreaks;
my $report = audit-groups($*IN.lines, :limit(5));
say "{$report.breaks} unexpected returns in {$report.rows} rows";
for $report.examples -> $b {
    say "first={$b.first} last={$b.previous} resumed={$b.resumed}";
}
exit ($report.contiguous ?? 0 !! 1);
