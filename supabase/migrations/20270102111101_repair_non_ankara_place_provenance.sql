-- Repair non-Ankara place provenance that was incorrectly attributed to Ankara.
-- Preserve place names, coordinates and active state; only correct provenance/review metadata.
update public.places
set
  source_url = case
    when slug like 'osm-%' and external_id ~ '^(node|way|relation)/[0-9]+$'
      and (source_url is null or lower(source_url) like 'https://ankara.ktb.gov.tr/%')
      then 'https://www.openstreetmap.org/' || external_id
    when lower(coalesce(source_url,'')) like 'https://ankara.ktb.gov.tr/%'
      then null
    else source_url
  end,
  external_source = case
    when slug like 'osm-%' and external_id ~ '^(node|way|relation)/[0-9]+$'
      then 'OpenStreetMap contributors'
    when external_source ilike '%Ankara İl Kültür%'
      then null
    else external_source
  end,
  content_review_status = 'needs_review',
  verified = false,
  verified_at = null,
  trust_score = least(trust_score, 50)
where city <> 'Ankara'
  and (
    external_source ilike '%Ankara İl Kültür%'
    or lower(coalesce(source_url,'')) like 'https://ankara.ktb.gov.tr/%'
    or (slug like 'osm-%' and source_url is null and external_id ~ '^(node|way|relation)/[0-9]+$')
  );
