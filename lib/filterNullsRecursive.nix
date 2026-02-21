{lib}: rec {
  filterNullsRecursive = val:
    if lib.isAttrs val
    then let
      pruned = lib.filterAttrs (_: v: v != null) (lib.mapAttrs (_: filterNullsRecursive) val);
    in
      if pruned == {}
      then null
      else pruned
    else if lib.isList val
    then let
      pruned = lib.filter (v: v != null) (map filterNullsRecursive val);
    in
      if pruned == []
      then null
      else pruned
    else val;
}
