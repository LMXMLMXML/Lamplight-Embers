shader_type canvas_item;
render_mode unshaded;
uniform vec4 ink : source_color;
uniform vec4 shadow : source_color;
uniform vec4 midtone : source_color;
uniform vec4 bright : source_color;
uniform vec4 sky : source_color;
varying vec4 flags;
void vertex(){
    flags=COLOR;
}
float coverage(vec4 px){
    if(flags.r>.72 && flags.r<.82 && distance(px.rgb,vec3(1.,.251,.251))<.04){
        return 0.;
    }
    return px.a;
}
void fragment(){
    if (TEXTURE_PIXEL_SIZE.x>.99 && TEXTURE_PIXEL_SIZE.y>.99){ COLOR=flags; } else {
    vec4 src=texture(TEXTURE,UV);
    vec2 dx=dFdx(UV);
    vec2 dy=dFdy(UV);
    float up=coverage(texture(TEXTURE,UV-dy));
    float dn=coverage(texture(TEXTURE,UV+dy));
    float lf=coverage(texture(TEXTURE,UV-dx));
    float rt=coverage(texture(TEXTURE,UV+dx));
    float a=coverage(texture(TEXTURE,UV));
    float edge=max(max(up,dn),max(lf,rt));
    if(max(a,edge)<.07){ discard; }
    float lum=dot(src.rgb,vec3(.27,.56,.17));
    float top=1.-UV.y;
    float level=lum;
    // Preserve dark ink in high-contrast sprites; lift details on tiny dark enemies.
    if(flags.r<.2){
        level=clamp(.14+lum*1.36+top*.16,0.,1.);
    }else if(flags.r<.42 || (flags.r>.72 && flags.r<.82)){
        level=lum>.7 ? .58+.34*top : lum*.48;
    }
    float band=floor(clamp(level,0.,1.)*8.+.45)/8.;
    vec3 base=mix(ink.rgb,shadow.rgb,smoothstep(.0,.25,band));
    base=mix(base,midtone.rgb,smoothstep(.18,.58,band));
    base=mix(base,bright.rgb,smoothstep(.5,.85,band));
    base=mix(base,sky.rgb,smoothstep(.8,1.,band));
    vec3 native_hue=src.rgb-vec3(lum);
    float native_weight=flags.r>.9 ? .40 : .22;
    if (flags.r>.48 && flags.r<.6) {
        base=mix(base,vec3(.18,.69,.70)*(.3+lum),.52);
        native_weight=.34;
    }
    vec3 color=base+native_hue*native_weight;
    color=clamp(color,ink.rgb,vec3(1.));
    float rim=clamp(1.-up,0.,1.);
    float lamp_edge=1.-(SCREEN_UV.x<.5 ? rt : lf);
    float heat=flags.b;
    color=mix(color,sky.rgb,.52*rim);
    color=mix(color,vec3(1.,.73,.39),heat*(.15+.55*lamp_edge));
    color=mix(color,ink.rgb,.27*(1.-dn)*(1.-rim));
    color=mix(color,vec3(1.,.92,.72),flags.g*.68);
    if(a<.12){
        color=ink.rgb;
        a=edge*.98;
    }
    if(flags.r<.04) color=mix(vec3(.035,.018,.08),vec3(.9,.38,.23),clamp(rim*.65+flags.g*.8,0.,1.));
    COLOR=vec4(color,a*flags.a);
}
}
