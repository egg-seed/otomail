json.array! @media_scaffolds do |media_scaffold|
  json.id             media_scaffold.id
  json.name           media_scaffold.name
  json.icon           media_scaffold.icon
  json.time_span      media_scaffold.time_span
  json.max_characters media_scaffold.max_characters
  json.email          media_scaffold.email
  json.enable         media_scaffold.enable
end
