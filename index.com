<!-- Chart 1: Vector space -->
<div id="vector-space" style="width:100%;max-width:980px;height:420px;margin:24px auto;border:1px solid #e5e7eb;border-radius:12px;background:#fff;"></div>

<!-- D3 v7 -->
<script src="https://cdn.jsdelivr.net/npm/d3@7"></script>
<script>
(function(){
  const el = document.getElementById('vector-space');
  const W = el.clientWidth, H = el.clientHeight;
  const margin = {t:24, r:24, b:28, l:36};
  const iw = W - margin.l - margin.r, ih = H - margin.t - margin.b;

  const svg = d3.select(el).append('svg').attr('width', W).attr('height', H);
  const g   = svg.append('g').attr('transform', `translate(${margin.l},${margin.t})`);

  // —— scales —— （坐标范围可按需调整）
  const x = d3.scaleLinear().domain([0,10]).range([0, iw]);
  const y = d3.scaleLinear().domain([0, 6]).range([ih, 0]);

  // —— light grid（密度无需一模一样）——
  g.append('g')
    .attr('class','grid-x')
    .call(d3.axisBottom(x).ticks(10).tickSize(ih).tickFormat(''))
    .selectAll('line').attr('y1',0).attr('stroke','#d1d5db');
  g.append('g')
    .attr('class','grid-y')
    .call(d3.axisLeft(y).ticks(6).tickSize(-iw).tickFormat(''))
    .selectAll('line').attr('x1',0).attr('stroke','#d1d5db');

  // —— arrow head —— 
  const defs = svg.append('defs');
  defs.append('marker')
    .attr('id','arrowHead')
    .attr('viewBox','0 -5 10 10')
    .attr('refX',10).attr('refY',0)
    .attr('markerWidth',8).attr('markerHeight',8)
    .attr('orient','auto')
    .append('path').attr('d','M0,-5L10,0L0,5').attr('fill','#111');

  defs.append('marker')
    .attr('id','arrowHeadBlue')
    .attr('viewBox','0 -5 10 10')
    .attr('refX',10).attr('refY',0)
    .attr('markerWidth',8).attr('markerHeight',8)
    .attr('orient','auto')
    .append('path').attr('d','M0,-5L10,0L0,5').attr('fill','#0ea5e9');

  // —— points (四个基向量位置，约略即可) —— 
  const P = {
    ea1: [8.6, 4.0],
    ea2: [4.8, 4.0],
    eb1: [6.0, 1.0],
    eb2: [2.2, 1.0]
  };

  // —— vectors（包含虚线、实线）——
  const vectors = [
    {from:'eb2', to:'ea1', color:'#111', dash:false},     // 斜上右
    {from:'eb2', to:'ea2', color:'#111', dash:false},     // 斜上
    {from:'eb1', to:'ea1', color:'#111', dash:false},     // 右上
    {from:'ea2', to:'eb1', color:'#0ea5e9', dash:true},   // 虚线向下
    {from:'ea1', to:'eb2', color:'#0ea5e9', dash:true}    // 虚线穿过
  ];

  // 容器：便于 hover 高亮
  const lines = g.append('g').attr('class','vectors')
    .selectAll('line.vec').data(vectors).enter().append('line')
    .attr('class','vec')
    .attr('x1', d => x(P[d.from][0]))
    .attr('y1', d => y(P[d.from][1]))
    // 初始与起点重合，用于进入动画
    .attr('x2', d => x(P[d.from][0]))
    .attr('y2', d => y(P[d.from][1]))
    .attr('stroke', d => d.color)
    .attr('stroke-width', 2)
    .attr('stroke-dasharray', d => d.dash ? '6 4' : null)
    .attr('marker-end', d => d.dash ? 'url(#arrowHeadBlue)' : 'url(#arrowHead)');

  // —— 进入动画：线段从起点“长出来” —— 
  lines.transition().delay((d,i)=>i*120).duration(900)
       .attr('x2', d => x(P[d.to][0]))
       .attr('y2', d => y(P[d.to][1]));

  // —— 交互：悬停高亮该向量，其它降暗 —— 
  lines.on('mouseenter', function(){
      d3.selectAll('.vec').attr('opacity', .15);
      d3.select(this).attr('opacity', 1).attr('stroke-width', 3);
    })
    .on('mouseleave', function(){
      d3.selectAll('.vec').attr('opacity', 1).attr('stroke-width', 2);
    });

  // —— labels（用 Unicode 上下标简写即可）——
  const labels = [
    {p:'ea1', txt:'e^α₁'}, {p:'ea2', txt:'e^α₂'},
    {p:'eb1', txt:'e^β₁'}, {p:'eb2', txt:'e^β₂'}
  ];
  g.selectAll('.lbl').data(labels).enter().append('text')
    .attr('class','lbl').attr('font-style','italic').attr('font-size',22)
    .attr('x', d => x(P[d.p][0])+6).attr('y', d => y(P[d.p][1])+6)
    .text(d => d.txt);

})();
</script>
