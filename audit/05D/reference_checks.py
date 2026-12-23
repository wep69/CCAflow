import json, sys, numpy as np
from scipy.stats import rankdata, spearmanr, kendalltau
phase=sys.argv[1]; checks={}; results={}
def ck(k,b): checks[k]=bool(b)
def rank(v):
 v=np.asarray(v,float); return rankdata(-v) if np.all(np.isfinite(v)) else np.full(len(v),np.nan)
def w(r):
 n,m=r.shape; t=sum(sum(c**3-c for c in np.unique(r[:,j],return_counts=True)[1]) for j in range(m)); d=m*m*(n**3-n)-m*t
 return 12*np.sum((r.sum(1)-m*(n+1)/2)**2)/d if d>0 else np.nan
if phase=='05C':
 ck('midrank_ties',np.array_equal(rank([8,8,3,1]),[1.5,1.5,3,4]));ck('strict_unknown',np.isnan(rank([8,np.nan,3])).all());ck('absolute_direction',np.array_equal(rank(abs(np.array([-8,2,3]))),[1,3,2]));ck('low_direction',np.array_equal(rank(-np.array([8,2,3])),[3,1,2]));ck('competition_ties',np.array_equal(rankdata(-np.array([8,8,3,1]),method='min'),[1,1,3,4]));ck('independent_blocks',np.array_equal(np.concatenate([rank([10,20]),rank([1,2,3])]),[2,1,3,2,1]));ck('singleton',rank([3])[0]==1)
elif phase=='05D':
 s=np.array([[3,1],[1,3],[2,2],[1,1],[0,0]]);r=np.column_stack([rank(s[:,j]) for j in range(2)]);n=len(s);mu=r.mean(1);b=(n-mu)/(n-1)
 ck('mean_borda_equivalence',np.array_equal(rank(-mu),rank(b)));ck('weighted_single_criterion',np.array_equal(rank(-(r@np.array([1,0]))),r[:,0]));ck('median',np.allclose(np.median(r,axis=1),mu));ck('identical_tied_W',np.isclose(w(np.array([[1.5,1.5],[1.5,1.5],[3,3]])),1));ck('opposite_W',w(np.array([[1,3],[2,2],[3,1]]))==0);ck('undefined_W',np.isnan(w(np.full((3,2),2))));ck('spearman_opposite',np.isclose(spearmanr([1,2,3],[3,2,1]).statistic,-1));ck('kendall_opposite',np.isclose(kendalltau([1,2,3],[3,2,1]).statistic,-1));ck('jaccard_ties',len({0,1}&{1,2})/len({0,1}|{1,2})==1/3)
 left=list(range(n)); fronts=np.zeros(n,int);k=1
 while left:
  best=[i for i in left if not any(np.all(s[j]>=s[i]) and np.any(s[j]>s[i]) for j in left if j!=i)]; fronts[best]=k;left=[i for i in left if i not in best];k+=1
 ck('pareto_layers',np.array_equal(fronts,[1,1,1,2,3]));results={'scores':s.tolist(),'ranks':r.tolist(),'mean':mu.tolist(),'borda':b.tolist(),'pareto_fronts':fronts.tolist(),'kendall_w':float(w(r))}
else:
 m=np.array([[1,np.nan,1],[0,0,0],[np.nan,1,np.nan]],float);counts=np.stack([(m==1).sum(0),(m==0).sum(0),np.isnan(m).sum(0)])
 ck('counts_partition',np.all(counts.sum(0)==m.shape[0]));ck('unknown_not_rejection',counts[2,0]==1 and counts[1,0]==1);ck('long_table_cardinality',m.size==9);ck('distinct_labels',len(set(['Rule 1: Consensus','Consensus']))==2);results={'selection_counts_by_rule':counts.tolist()}
print(json.dumps(dict(phase=phase,checks=checks,passed=sum(checks.values()),total=len(checks),reference=results,scope='Independent mathematical reference; R implementation not executed'),indent=2));assert all(checks.values())
