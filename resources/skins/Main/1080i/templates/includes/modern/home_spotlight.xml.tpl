<!-- Modern TV Spotlight Hero & Editorial Scrim -->
<control type="group">
    <visible>String.IsEmpty(Window.Property(search.dialog))</visible>
    <!-- Full-bleed vignette scrim over dynamic fanart -->
    <control type="image">
        <posx>0</posx>
        <posy>0</posy>
        <width>1920</width>
        <height>1080</height>
        <texture>script.plex/modern/scrims/spotlight-scrim.png</texture>
        <colordiffuse>{{ theme.colors.scrim }}</colordiffuse>
    </control>

    <!-- Upper-right status strip: active section pill, live clock, subtle Plex mark -->
    <control type="group">
        <posx>0</posx>
        <posy>{{ vscale(24) }}</posy>
        <control type="label">
            <visible>!String.IsEmpty(Window.Property(section.active.title))</visible>
            <right>310</right>
            <posy>0</posy>
            <width>480</width>
            <height>{{ vscale(44) }}</height>
            <font>font12</font>
            <align>right</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.accent }}</textcolor>
            <label>[UPPERCASE]$INFO[Window.Property(section.active.title)][/UPPERCASE]</label>
        </control>
        <control type="label">
            <right>162</right>
            <posy>0</posy>
            <width>140</width>
            <height>{{ vscale(44) }}</height>
            <font>font12</font>
            <align>right</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.text }}</textcolor>
            <label>$INFO[System.Time]</label>
        </control>
        <control type="image">
            <posx>138r</posx>
            <posy>{{ vscale(6) }}</posy>
            <width>84</width>
            <height>{{ vscale(36) }}</height>
            <aspectratio>keep</aspectratio>
            <colordiffuse>CCFFFFFF</colordiffuse>
            <texture>script.plex/home/plex.png</texture>
        </control>
    </control>

    <!-- Spotlight metadata area (x=140..1240, y=46..412) -->
    <control type="group">
        <visible>!String.IsEmpty(Window.Property(spotlight.title))</visible>
        <animation effect="fade" start="0" end="100" time="200" reversible="true">VisibleChange</animation>
        <posx>140</posx>
        <posy>{{ vscale(46) }}</posy>
        <width>1120</width>
        <height>{{ vscale(366) }}</height>

        <!-- Clear logo when available -->
        <control type="image">
            <visible>!String.IsEmpty(Window.Property(spotlight.clearlogo))</visible>
            <posx>0</posx>
            <posy>0</posy>
            <width>560</width>
            <height>{{ vscale(108) }}</height>
            <aspectratio align="left" aligny="bottom">keep</aspectratio>
            <fadetime>200</fadetime>
            <texture background="true">$INFO[Window.Property(spotlight.clearlogo)]</texture>
        </control>

        <!-- Written title fallback -->
        <control type="label">
            <visible>String.IsEmpty(Window.Property(spotlight.clearlogo))</visible>
            <posx>0</posx>
            <posy>{{ vscale(28) }}</posy>
            <width>1080</width>
            <height>{{ vscale(80) }}</height>
            <font>font45</font>
            <align>left</align>
            <aligny>bottom</aligny>
            <scroll>false</scroll>
            <textcolor>{{ theme.colors.text }}</textcolor>
            <shadowcolor>AA000000</shadowcolor>
            <label>[B]$INFO[Window.Property(spotlight.title)][/B]</label>
        </control>

        <!-- Episode / Tagline subtitle -->
        <control type="label">
            <visible>!String.IsEmpty(Window.Property(spotlight.subtitle))</visible>
            <posx>0</posx>
            <posy>{{ vscale(116) }}</posy>
            <width>1040</width>
            <height>{{ vscale(34) }}</height>
            <font>font13</font>
            <align>left</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.accent }}</textcolor>
            <shadowcolor>88000000</shadowcolor>
            <label>[B]$INFO[Window.Property(spotlight.subtitle)][/B]</label>
        </control>

        <!-- Metadata strip: Content rating pill + Year / Duration / Rating / Genres -->
        <control type="grouplist">
            <posx>0</posx>
            <posy>{{ vscale(156) }}</posy>
            <width>1080</width>
            <height>{{ vscale(36) }}</height>
            <orientation>horizontal</orientation>
            <itemgap>14</itemgap>
            <align>left</align>
            <usecontrolcoords>true</usecontrolcoords>
            <control type="button">
                <visible>!String.IsEmpty(Window.Property(spotlight.content_rating))</visible>
                <enable>false</enable>
                <width>auto</width>
                <height>{{ vscale(32) }}</height>
                <posy>{{ vscale(2) }}</posy>
                <font>font10</font>
                <align>center</align>
                <aligny>center</aligny>
                <textcolor>{{ theme.colors.text }}</textcolor>
                <disabledcolor>{{ theme.colors.text }}</disabledcolor>
                <textoffsetx>14</textoffsetx>
                <texturefocus border="22">{{ theme.modern.assets.chip_idle }}</texturefocus>
                <texturenofocus border="22">{{ theme.modern.assets.chip_idle }}</texturenofocus>
                <label>$INFO[Window.Property(spotlight.content_rating)]</label>
            </control>
            <control type="label">
                <visible>!String.IsEmpty(Window.Property(spotlight.meta))</visible>
                <width max="920">auto</width>
                <height>{{ vscale(36) }}</height>
                <font>font12</font>
                <align>left</align>
                <aligny>center</aligny>
                <textcolor>{{ theme.colors.text_muted }}</textcolor>
                <shadowcolor>88000000</shadowcolor>
                <label>$INFO[Window.Property(spotlight.meta)]</label>
            </control>
        </control>

        <!-- Plot synopsis -->
        <control type="textbox">
            <visible>!String.IsEmpty(Window.Property(spotlight.summary))</visible>
            <posx>0</posx>
            <posy>{{ vscale(202) }}</posy>
            <width>920</width>
            <height>{{ vscale(148) }}</height>
            <font>font12</font>
            <align>left</align>
            <textcolor>{{ theme.colors.text_muted }}</textcolor>
            <shadowcolor>88000000</shadowcolor>
            <label>$INFO[Window.Property(spotlight.summary)]</label>
        </control>
    </control>
</control>
