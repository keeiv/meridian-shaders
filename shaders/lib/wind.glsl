/**
 * The wind in what grows: grass and flowers lean from their foot, leaves stir where they hang. Only out in the open,
 * and more in rain. The same in the world and in its shadow, so a shadow moves with what casts it.
 * Needs frameTimeCounter and rainStrength.
 */

// how far a vertex of a growing thing is pushed: place is in the world; id the block's id; top 1 for the upper
// corners of a plant's picture; open how much sky it is under
vec3 sway(vec3 place, int id, float top, float open) {
#ifdef WAVING
	// a two-block plant bends as one: its upper half starts where the lower one's top has gone
	float plant = id == ID_PLANT ? top : id == ID_PLANT_UPPER ? 1.0 + top : 0.0;
	float leaf = id == ID_LEAF ? 1.0 : 0.0;
	float reach = (plant * 0.085 + leaf * 0.028) * open * (1.0 + 0.8 * rainStrength);
	if (reach <= 0.0) {
		return vec3(0.0);
	}
	float t = frameTimeCounter;
	float phase = dot(place.xz, vec2(0.71, 0.43));
	// a slow gust rolls across the field, and each blade trembles on top of it
	float gust = 0.55 + 0.45 * sin(t * 0.55 + place.x * 0.045 + place.z * 0.03);
	float lean = sin(t * 1.7 + phase) * 0.65 + sin(t * 2.9 + phase * 1.6) * 0.25;
	float side = sin(t * 2.1 + phase * 0.8) * 0.35;
	return vec3(lean, leaf * 0.35 * sin(t * 2.5 + phase * 1.3), lean * 0.55 + side) * reach * gust;
#else
	return vec3(0.0);
#endif
}
