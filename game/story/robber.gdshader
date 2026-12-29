shader_type canvas_item;

uniform float pull = 0.0;
uniform float reach = 0.0;
uniform float slip = 0.0;
uniform vec2 gaze = vec2(0.0, 1.0);

// Extend the canvas to the right while keeping coordinates in portrait pixels.
void vertex() {
	VERTEX.x *= 2.5;
	UV.x *= 2.5;
}

const vec2 SIZE = vec2(1024.0, 1536.0);

vec4 sample_at(sampler2D art, vec2 p) {
	return texture(art, p / SIZE);
}

// Forearm and knuckles traced in the original portrait.
float arm(vec2 p) {
	float y = p.y;
	float l = mix(644.0, 607.0, clamp((y-650.0)/99.0,0.0,1.0));
	l -= 36.0 * smoothstep(741.0,805.0,y) + 6.0 * smoothstep(800.0,836.0,y);
	float r = 711.0 - 0.454 * (y-650.0) + 23.0 * smoothstep(764.0,816.0,y);
	return smoothstep(l-1.0,l+1.0,p.x) * (1.0-smoothstep(r-1.0,r+1.0,p.x));
}

vec4 portrait(sampler2D art, vec2 p) {
	// Tilt the head around the collar and move both irises within the eyelids.
	if (p.y < 268.0) {
		float weight = 1.0-smoothstep(155.0,268.0,p.y);
		p -= weight * gaze * vec2(14.0,9.0);
		p.y -= weight * (p.x-465.0) * (gaze.x * 0.09 + max(gaze.y,0.0)*0.22);
		vec2 eye = p.x < 480.0 ? vec2(453.0,113.0) : vec2(506.0,107.0);
		vec2 d = p-eye;
		d.y += d.x*0.12;
		float mask = 1.0-smoothstep(0.65,1.0,length(d/vec2(15.0,5.3)));
		p.x += mask * (4.0-6.0*gaze.x);
		p.y -= mask * (1.0+3.5*gaze.y);
	}
	vec4 original = sample_at(art,p);
	if (pull < 0.1 || p.x < 510.0 || p.y < 258.0 || p.y > 845.0) {
		return original;
	}
	vec4 base = original;
	// Continue the trouser fabric under the purse up to the wrist.
	if (p.y > 660.0 && p.y < 840.0 && p.x > 510.0) {
		vec4 cloth = sample_at(art,vec2(522.0-(p.x-540.0)*0.18,p.y));
		cloth.a *= 1.0-smoothstep(633.0,637.0,p.x);
		base = mix(base,cloth,smoothstep(510.0,539.0,p.x)*smoothstep(660.0,675.0,p.y)*(1.0-smoothstep(830.0,840.0,p.y)));
		if (p.x>638.0) { base = vec4(0.0); }
	}
	if (p.y > 586.0 && p.x > 736.0-(p.y-593.0)*0.37) {
		base = vec4(0.0);
	}
	// Blend the two sides of the original strap, following the shoulder slope.
	float sx = 549.0 + (690.0-p.y)*0.096;
	sx -= 4.0*smoothstep(400.0,515.0,690.0-p.y);
	sx += 25.0*exp(-max(0.0,p.y-266.0)/19.0);
	float width = 17.0 + 24.0*(1.0-smoothstep(270.0,300.0,p.y));
	if (abs(p.x-sx)<width && p.y<677.0) {
		float k = smoothstep(-width,width,p.x-sx);
		float slope = mix(0.32,-0.18,smoothstep(300.0,600.0,p.y));
		vec2 a = vec2(sx-width,p.y+(sx-width-p.x)*slope);
		vec2 b = vec2(sx+width,p.y+(sx+width-p.x)*slope);
		base = mix(sample_at(art,a),sample_at(art,b),k);
		if (p.y<295.0) {
			float line = 262.0 + (p.x-610.0)*0.34;
			base = mix(sample_at(art,vec2(566.0+0.15*(p.x-610.0),282.0)),base,smoothstep(line+2.0,line+22.0,p.y));
			base.a = smoothstep(line-1.0,line+1.0,p.y);
		}
	}
	// The contact point follows the shoulder cap, upper arm and elbow.
	vec2 q = p-vec2(pull,0.0);
	float slide = smoothstep(0.08,1.0,reach);
	vec2 contact = vec2(619.0 + 65.0*smoothstep(0.0,0.45,reach) + 52.0*slide,
		264.0 + 43.0*smoothstep(0.0,0.45,reach) + 214.0*slide);
	contact = mix(contact,vec2(650.0+pull,606.0),slip);
	// Two quadratic curves share a horizontal tangent over the arm.
	float rise = 694.0-contact.y;
	float u = sqrt(clamp((p.y-contact.y)/rise,0.0,1.0));
	float bend = mix(52.0,93.0,slip);
	for (int i=0; i<2; i++) {
		float sign_x = i==0 ? -1.0 : 1.0;
		float delta_x = pull + (i==0 ? 549.0 : 751.0) - contact.x;
		float offset = sign_x*bend;
		float x = contact.x + 2.0*offset*u*(1.0-u) + delta_x*u*u;
		vec2 tangent = vec2(offset*(1.0-2.0*u)+delta_x*u,rise*u);
		float edge = (p.x-x)*tangent.y/max(0.01,length(tangent));
		// Near the crest the tangent is horizontal. Measure against short
		// segments so the strap retains its width around the bend.
		if (p.y<contact.y+16.0 && p.y>contact.y-8.0) {
			vec2 previous = contact;
			edge = 100.0;
			for (int j=1; j<=10; j++) {
				float f = float(j)*0.055;
				vec2 next_pt = contact + vec2(2.0*offset*f*(1.0-f)+delta_x*f*f,rise*f*f);
				vec2 segment = next_pt-previous;
				vec2 diff = p-previous;
				float k = clamp(dot(diff,segment)/dot(segment,segment),0.0,1.0);
				edge = min(edge,length(diff-k*segment));
				previous = next_pt;
			}
		} else if (p.y<=contact.y-8.0) {
			edge = 100.0;
		}
		if (p.y<701.0 && abs(edge)<7.0) {
			vec4 leather = sample_at(art,vec2(573.0+edge*0.8,425.0));
			float coverage = 1.0-smoothstep(5.5,7.0,abs(edge));
			if (i==1) {
				coverage *= 1.0-base.a*smoothstep(contact.y,contact.y+13.0,p.y);
			}
			base = mix(base,leather,coverage);
		}
	}
	// Reconstruct the hidden flap using the unoccluded leather beside the clasp.
	float v = q.y + 0.097*(q.x-550.0);
	if (q.x>=545.0 && q.x<=779.0 && v>=695.0 && v<=840.0) {
		vec4 bag = sample_at(art,q);
		if (q.x>565.0 && q.x<700.0) {
			float u = 718.0 + 0.21*(q.x-565.0);
			vec4 patch = sample_at(art,vec2(u,v-0.097*(u-550.0)));
			float hidden = arm(q);
			if (q.x<681.0 && q.x>570.0 && q.y>685.0) {
				hidden = max(hidden, smoothstep(570.0,578.0,q.x)*(1.0-smoothstep(668.0,681.0,q.x)));
			}
			bag = mix(bag,patch,hidden);
		}
		bag.a *= smoothstep(699.0,701.0,v)*(1.0-smoothstep(831.0,834.0,v));
		bag.a *= smoothstep(545.0,547.0,q.x);
		base = mix(base,bag,bag.a);
	}
	if (p.y>646.0 && p.y<841.0) {
		base = mix(base,original,arm(p));
	}
	return base;
}

void fragment() {
	COLOR = portrait(TEXTURE,UV*SIZE);
}
