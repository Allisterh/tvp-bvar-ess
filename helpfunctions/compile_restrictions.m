function C = compile_restrictions(R, names, n, dates)
% From the table of restrictions.m to arrays. Sign restriction r says that
% sign(r) * response of variable var(r) to shock shock(r) after month(r) months is > 0.
% Restrictions on a difference "A-B" have the second variable in minus(r) (0 otherwise).
% dates: the months of the sample. off(r,t) is true if restriction r is not imposed at date t;
% floor(r,t) is what the restriction must exceed: 0, or -Inf when it is not imposed.
C.shocks = unique(string(R.shock),'stable')';  C.s = numel(C.shocks);
C.shock = [];  C.var = [];  C.month = [];  C.sign = [];  C.minus = [];  zero = false(n,C.s);
C.off = false(0, numel(dates));
for i = 1:height(R)
    j = find(C.shocks == R.shock(i));  pair = split(R.variable(i),"-");  v = find(names == pair(1));  h = R.months{i};
    assert(isscalar(v), 'restrictions.m: unknown variable %s', R.variable(i));
    off = false(1, numel(dates));
    if ismember('not_in', R.Properties.VariableNames) && ~isempty(R.not_in{i})
        w = R.not_in{i};  assert(isdatetime(w) && numel(w)==2, 'restrictions.m: "not in" must be [first last] month');
        off = (dates(:) >= w(1) & dates(:) <= w(2))';
    end
    if R.sign(i) == 0
        assert(isequal(h,0), 'restrictions.m: zeros are only allowed on impact (month 0)');
        assert(isscalar(pair), 'restrictions.m: no zeros on differences');  zero(v,j) = true;
        assert(~any(off), 'restrictions.m: zeros are imposed at every date');
    else
        C.shock = [C.shock repmat(j,1,numel(h))];  C.var = [C.var repmat(v,1,numel(h))];
        C.month = [C.month h(:)'];  C.sign = [C.sign repmat(R.sign(i),1,numel(h))];
        w = 0;  if numel(pair)==2, w = find(names == pair(2)); end
        C.minus = [C.minus repmat(w,1,numel(h))];  C.off = [C.off; repmat(off,numel(h),1)];
    end
end
C.nr = numel(C.shock);  C.H = max([0 C.month]);
C.floor = zeros(C.nr, numel(dates));  C.floor(C.off) = -inf;

% The impact response is L*q with L lower triangular. If the variables with a zero come first
% in the VAR, the zeros are zeros in the first elements of q, whatever the value of Sigma_t
C.nzero = sum(zero,1);
for j = 1:C.s
    assert(all(zero(1:C.nzero(j),j)), 'Zeros of shock %s: those variables must come first in main.m', C.shocks(j));
end
C.mask = (1:n)' > C.nzero;                        % elements of Q that are not zero
[~, C.order] = sort(C.nzero,'descend');           % columns with more zeros are built first
assert(all(n - C.nzero(C.order) >= 1:C.s), 'Too many zero restrictions');
end