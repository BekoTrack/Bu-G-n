-- Keep one canonical record for each confirmed duplicate place.
update public.places
set is_active=false,content_review_status='rejected',verified=false,verified_at=null,trust_score=0
where id in (
 '1f41e405-f473-49c3-92ec-cfb4831d8fb1', -- duplicate OSM node; keep bridge way
 '72e939a6-a3dd-42d2-90d2-3dbc4b3aef13', -- duplicate Kent Ormanı node
 '649d1142-236e-44ef-af26-136a0d958f69', -- duplicate Kent Ormanı node
 '7c87ce4e-ba6a-4096-af36-82f92b3d3724'  -- duplicate Kent Ormanı node
);
