shader_type spatial;
render_mode cull_disabled;

uniform int fase;
uniform vec3 base : source_color;
uniform vec3 luz : source_color;
uniform vec3 detalhe : source_color;
uniform float tempo;
float grao(vec2 p) {
	vec3 a = fract(vec3(p.xyx)*vec3(0.1031,0.103,0.0973));
	a += dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float mancha(vec2 p) {
	vec2 i = floor(p);
	vec2 u = smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(grao(i),grao(i+vec2(1,0)),u.x),mix(grao(i+vec2(0,1)),grao(i+1.),u.x),u.y);
}
void fragment() {
	vec2 p = UV;
	float raio = length(p);
	float n = mancha(p*0.55);
	float areia = mancha(p*3.7);
	if (raio > 13.7 + 3.4*n + areia) { discard; }
	vec3 cor = mix(base,luz,clamp(.1 + .65*n + .25*areia,0.,1.));
	float faixa = 0.;
	float rugosa = .91;
	if(fase==5){
		float fluxo = mancha(vec2(p.x*1.6+sin(p.y*2.+tempo)*.22,p.y*4.+tempo*1.8));
		faixa = .61*smoothstep(.73,.88,fluxo);
		cor = mix(cor,luz,fluxo*.56);
		rugosa = .32;
	} else if(fase==3 || fase==6 || fase==8 || fase==10){
		vec2 tile = p * (fase==8 ? vec2(1.42,2.4) : vec2(.73,1.13));
		tile.x += .5*mod(floor(tile.y),2.);
		vec2 dist = abs(fract(tile)-.5);
		float borda = smoothstep(.441,.497,max(dist.x,dist.y)+.018*areia);
		cor *= (.72+.41*grao(floor(tile)))*(1.-.43*borda);
		if(fase==3 || fase==10){
			float r = abs(fract(raio*.26)-.5);
			faixa = smoothstep(.475,.49,r) * (.25+.45*n);
		}
	} else if(fase==4 || fase==9){
		faixa = smoothstep(.46,.49,abs(fract(n*2.7+.1*areia)-.5))*.38;
		cor = mix(cor,luz,smoothstep(.36,.75,n));
		rugosa = .45;
	} else {
		float sulco = smoothstep(.09,.14,abs(abs(p.x+.4*sin(.5*p.y))-1.1));
		cor *= .77+.23*sulco;
		if(fase==7){cor *= .9+.12*sin(raio*4.+n*6.);}
	}
	ALBEDO = mix(cor,detalhe,faixa)*(.92+.13*grao(floor(p*24.)));
	ROUGHNESS = rugosa;
}
