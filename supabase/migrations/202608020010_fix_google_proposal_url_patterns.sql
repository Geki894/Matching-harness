create or replace function public.is_supported_proposal_url(p_url text)
returns boolean
language sql
immutable
as $$
  select nullif(trim(coalesce(p_url, '')), '') is null
    or trim(p_url) ~ '^https://drive[.]google[.]com/file/d/[^/?#]+([/?#].*)?$'
    or trim(p_url) ~ '^https://docs[.]google[.]com/document/d/[^/?#]+([/?#].*)?$'
    or trim(p_url) ~ '^https://drive[.]google[.]com/(open|uc)[?]([^#]*&)?id=[^&#]+'
$$;
