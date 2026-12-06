{% if core.layout == "modern" %}
{% with bw = attr.width|default(140) & bh = attr.height|default(112) %}
<control type="group">
    {% if visible and not allowhiddenfocus %}<visible>{{ visible }}</visible>{% endif %}
    <posx>{{ attr.posx|default(0) }}</posx>
    <posy>{{ attr.posy|default(0)|vscale }}</posy>
    <width>{{ bw }}</width>
    <height>{{ bh|vscale }}</height>
    {% with pill_w = bw|sub(40) & pill_h = bh|sub(34) %}
    <control type="image">
        {% if visible %}<visible>[{{ visible }}] + !Control.HasFocus({{ id }})</visible>{% else %}<visible>!Control.HasFocus({{ id }})</visible>{% endif %}
        <posx>{{ bw|sub(pill_w)|div(2) }}</posx>
        <posy>{{ bh|sub(pill_h)|div(2)|vscale }}</posy>
        <width>{{ pill_w }}</width>
        <height>{{ pill_h|vscale }}</height>
        <texture border="24">{{ theme.modern.assets.osd_btn_idle }}</texture>
    </control>
    <control type="image">
        {% if visible %}<visible>[{{ visible }}] + Control.HasFocus({{ id }})</visible>{% else %}<visible>Control.HasFocus({{ id }})</visible>{% endif %}
        <animation effect="zoom" start="100" end="108" time="100" center="auto" reversible="true">Focus</animation>
        <posx>{{ bw|sub(pill_w)|div(2)|sub(4) }}</posx>
        <posy>{{ bh|sub(pill_h)|div(2)|sub(4)|vscale }}</posy>
        <width>{{ pill_w|add(8) }}</width>
        <height>{{ pill_h|add(8)|vscale }}</height>
        <texture border="24">{{ theme.modern.assets.osd_btn_focus }}</texture>
    </control>
    {% endwith %}
    <control type="button" id="{{ id }}">
        {% if visible %}<visible{% if allowhiddenfocus %} allowhiddenfocus="true"{% endif %}>{{ visible }}</visible>{% endif %}
        <hitrect x="{{ hitrect.x|default(40) }}" y="{{ hitrect.y|default(40)|vscale }}" w="{{ hitrect.w|default(96) }}" h="{{ hitrect.h|default(60)|vscale }}" />
        {% if enable %}<enable>{{ enable }}</enable>{% endif %}
        {% if elements %}{% spaceless %} {# simple key/value elements #}
            {% for var, value in elements %}<{{ var }}>{{ value }}</{{ var }}>{% endfor %}{% endspaceless %}
        {% endif %}
        <animation effect="zoom" start="100" end="108" time="100" center="auto" reversible="true">Focus</animation>
        {% for direction in ("onleft", "onright", "onup", "ondown") %}{% spaceless %}
            {% if resolve("direction") %}<{{ direction }}>{{ resolve("direction") }}</{{ direction }}>{% endif %}
        {% endspaceless %}{% endfor %}
        <posx>0</posx>
        <posy>0</posy>
        <width>{{ bw }}</width>
        <height>{{ bh|vscale }}</height>
        <font>{{ font|default("font12") }}</font>
        <texturefocus colordiffuse="{{ theme.colors.icon_on_pill_focus }}">{{ theme.assets.buttons.base }}{{ name }}{{ theme.assets.buttons.focusSuffix }}.png</texturefocus>
        <texturenofocus colordiffuse="{{ theme.colors.button_nofocus }}">{{ theme.assets.buttons.base }}{{ name }}.png</texturenofocus>
        <label> </label>
        {% if xml %}{% spaceless %} {# complex elements #}
            {% for element in xml %}
                <{{ element.type}}{% if element.attrs %} {% for name, value in attrs %}{{ name }}="{{ value }}"{% if not loop.is_last %} {% endif %}{% endfor %}{% endif %}>{{ element.value }}</{{ element.type }}>
            {% endfor %}
        {% endspaceless %}{% endif %}
    </control>
</control>
{% endwith %}
{% else %}
<control type="button" id="{{ id }}">
    {% if visible %}<visible{% if allowhiddenfocus %} allowhiddenfocus="true"{% endif %}>{{ visible }}</visible>{% endif %}
    <hitrect x="{{ hitrect.x|default(40) }}" y="{{ hitrect.y|default(40)|vscale }}" w="{{ hitrect.w|default(96) }}" h="{{ hitrect.h|default(60)|vscale }}" />
    {% if enable %}<enable>{{ enable }}</enable>{% endif %}
    {% if elements %}{% spaceless %} {# simple key/value elements #}
        {% for var, value in elements %}<{{ var }}>{{ value }}</{{ var }}>{% endfor %}{% endspaceless %}
    {% endif %}
    {% if name == "play" and theme.buttons.zoomPlayButton %}
        <animation effect="zoom" start="100" end="124" time="100" center="63,{{ vscale(50) }}" reversible="false" condition="Control.HasFocus({{ id }})">Conditional</animation>
        <animation effect="zoom" start="124" end="100" time="100" center="63,{{ vscale(50) }}" reversible="false" condition="!Control.HasFocus({{ id }})">Conditional</animation>
    {% endif %}
    {% for direction in ("onleft", "onright", "onup", "ondown") %}{% spaceless %}
        {% if resolve("direction") %}<{{ direction }}>{{ resolve("direction") }}</{{ direction }}>{% endif %}
    {% endspaceless %}{% endfor %}
    <posx>{{ attr.posx|default(0) }}</posx>
    <posy>{{ attr.posy|default(0)|vscale }}</posy>
    <width>{{ attr.width }}</width>
    <height>{{ attr.height|vscale }}</height>
    <font>{{ font|default("font12") }}</font>
    <texturefocus{% if theme.buttons.useFocusColor %} colordiffuse="{{ theme.buttons.focusColor|default(theme.colors.accent) }}"{% endif %}>{{ theme.assets.buttons.base }}{{ name }}{{ theme.assets.buttons.focusSuffix }}.png</texturefocus>
    <texturenofocus{% if theme.buttons.useNoFocusColor %} colordiffuse="{{ theme.buttons.noFocusColor|default(theme.colors.button_nofocus) }}"{% endif %}>{{ theme.assets.buttons.base }}{{ name }}.png</texturenofocus>
    <label> </label>
    {% if xml %}{% spaceless %} {# complex elements #}
        {% for element in xml %}
            <{{ element.type}}{% if element.attrs %} {% for name, value in attrs %}{{ name }}="{{ value }}"{% if not loop.is_last %} {% endif %}{% endfor %}{% endif %}>{{ element.value }}</{{ element.type }}>
        {% endfor %}
    {% endspaceless %}{% endif %}
</control>
{% endif %}
