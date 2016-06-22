{% for name in names %}
GRANT ALL PRIVILEGES ON `{{ name }}`.* TO {{ user }}@localhost IDENTIFIED BY '{{ password }}';
GRANT ALL PRIVILEGES ON `{{ name }}`.* TO {{ user }}@"%" IDENTIFIED BY '{{ password }}';
{% endfor %}
FLUSH PRIVILEGES;