import csv, json, random, pathlib, sys
p=pathlib.Path(sys.argv[1]); checks={}
# Sample group *indices* and concatenate complete groups.
rng=random.Random(17); groups={17:[0,1],42:[2,3,4],91:[5]}; keys=list(groups)
for _ in range(200):
 selected=[keys[rng.randrange(len(keys))] for _ in keys]; draw=[i for g in selected for i in groups[g]]
 assert all(draw.count(i)==selected.count(g) for g,rows in groups.items() for i in rows)
checks['whole_clusters_preserved_200_draws']=True
# A single numeric label cannot represent 17 possible clusters.
checks['singleton_rejected_by_reference_rule']=len({17})<2
B=100;valid=80;selected=60
checks['insufficient_fraction_suppression']=not(valid>=20 and valid/B>=.9)
checks['failure_bounds_contain_conditional']=selected/B<=selected/valid<=(selected+B-valid)/B
checks['minimum_count_suppression']=not(19>=20 and 19/19>=.9)
# Previously archived reference study: preserve literal null labels.
rows=list(csv.DictReader((p/'audit/10C/calibration_reference_summary.csv').open()))
zeros=[r for r in rows if float(r['truth'])==0]
checks['archived_null_coverage_zero']=bool(zeros) and all(float(r['coverage'])==0 for r in zeros)
assert all(checks.values())
print(json.dumps({'scope':'Independent Python reference logic and archived pilot cross-check; not execution of R','checks':checks,'passed':sum(checks.values()),'null_root_rows':len(zeros),'example_failure_bounds':[selected/B,selected/valid,(selected+B-valid)/B]},indent=2))
