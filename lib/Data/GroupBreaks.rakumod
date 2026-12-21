use v6.d;
unit module Data::GroupBreaks;

# Positions refer to the stream of supplied keys, starting at start-row.
class Break is export {
    has Int $.first is required;
    has Int $.previous is required;
    has Int $.resumed is required;
    method gap(--> Int) { $!resumed - $!previous - 1 }
}

class Audit is export {
    has Int $.rows is required;
    has Int $.groups is required;
    has Int $.runs is required;
    has List $.examples is required;
    method breaks(--> Int) { $!runs - $!groups }
    method contiguous(--> Bool) { self.breaks == 0 }
}

# Count each return to an earlier key, not every row of a resumed run.
sub audit-groups(Iterable:D $keys, Int:D :$limit where * >= 0 = 10,
                 Int:D :$start-row where * > 0 = 1 --> Audit) is export {
    my %first;
    my %last;
    my @examples;
    my Int $runs = 0;
    my Int $rows = 0;
    my Str $previous;
    for $keys.list -> $key {
        my $position = $start-row + $rows;
        die "Expected a defined string at row $position" unless $key ~~ Str:D;
        if !$rows || $previous ne $key {
            $runs++;
            if %last{$key}:exists {
                if @examples.elems < $limit {
                    @examples.push: Break.new(first => %first{$key},
                        previous => %last{$key}, resumed => $position);
                }
            } else {
                %first{$key} = $position;
            }
            $previous = $key;
        }
        %last{$key} = $position;
        $rows++;
    }
    Audit.new(:$rows, groups => %first.elems, :$runs, examples => @examples.List)
}
