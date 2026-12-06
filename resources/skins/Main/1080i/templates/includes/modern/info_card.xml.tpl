<!-- Modern Toggleable Now Playing Info Overlay (ID 805, toggled by Info / 'I' key) -->
<control type="group" id="805">
    <visible>!String.IsEmpty(Window.Property(show.info_card)) + String.IsEmpty(Window.Property(show.OSD)) + String.IsEmpty(Window.Property(show.PPI)) + !Window.IsVisible(osdvideosettings) + !Window.IsVisible(osdaudiosettings) + !Window.IsVisible(osdsubtitlesettings) + !Window.IsVisible(subtitlesearch) + !Window.IsActive(playerprocessinfo) + !Window.IsActive(selectdialog)</visible>
    <animation effect="fade" start="0" end="100" time="180" reversible="true">VisibleChange</animation>
    <posx>72</posx>
    <posy>{{ vscale(618) }}</posy>
    <width>1776</width>
    <height>{{ vscale(410) }}</height>

    <!-- Skinned Floating Info Card Surface -->
    <control type="image">
        <posx>0</posx>
        <posy>0</posy>
        <width>1776</width>
        <height>{{ vscale(410) }}</height>
        <texture border="36">{{ theme.modern.assets.info_card }}</texture>
    </control>

    <!-- Optional Cover Art inside Info Card -->
    {% if core.overlay_cover_art.show %}
    <control type="image">
        <visible>!String.IsEmpty(Window.Property(video.coverart))</visible>
        <posx>44</posx>
        <posy>{{ vscale(44) }}</posy>
        <width>164</width>
        <height>{{ vscale(246) }}</height>
        <aspectratio>scale</aspectratio>
        <texture diffuse="{{ theme.modern.masks.coverart }}" background="true">$INFO[Window.Property(video.coverart)]</texture>
    </control>
    {% endif %}

    {% with text_x = core.overlay_cover_art.info_text_x & text_w = core.overlay_cover_art.info_text_w %}
    <!-- Left Metadata Stack -->
    <control type="group">
        <posx>{{ text_x }}</posx>
        <posy>{{ vscale(40) }}</posy>
        <width>{{ text_w }}</width>
        <height>{{ vscale(258) }}</height>

        <!-- Eyebrow: NOW PLAYING / Current Chapter -->
        <control type="label">
            <posx>0</posx>
            <posy>0</posy>
            <width>{{ text_w }}</width>
            <height>{{ vscale(28) }}</height>
            <font>font10</font>
            <align>left</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.accent }}</textcolor>
            <label>[UPPERCASE][B]$ADDON[script.plexmod 36021][/B][/UPPERCASE]$INFO[Window.Property(info.chapter),  &#8226;  ]</label>
        </control>

        <!-- Primary Title -->
        <control type="label">
            <posx>0</posx>
            <posy>{{ vscale(30) }}</posy>
            <width>{{ text_w }}</width>
            <height>{{ vscale(48) }}</height>
            <font>font14</font>
            <align>left</align>
            <aligny>center</aligny>
            <scroll>true</scroll>
            <textcolor>{{ theme.colors.text }}</textcolor>
            <label>[B]$INFO[Window.Property(info.title)][/B]</label>
        </control>

        <!-- Subtitle (S02 - E05 Episode Title or Tagline) -->
        <control type="label">
            <visible>!String.IsEmpty(Window.Property(info.subtitle))</visible>
            <posx>0</posx>
            <posy>{{ vscale(80) }}</posy>
            <width>{{ text_w }}</width>
            <height>{{ vscale(32) }}</height>
            <font>font12</font>
            <align>left</align>
            <aligny>center</aligny>
            <scroll>true</scroll>
            <textcolor>{{ theme.colors.accent_secondary }}</textcolor>
            <label>$INFO[Window.Property(info.subtitle)]</label>
        </control>

        <!-- Rating Pill + Quality / Year / Runtime / Play Method Badges -->
        <control type="grouplist">
            <posx>0</posx>
            <posy>{{ vscale(120) }}</posy>
            <width>{{ text_w }}</width>
            <height>{{ vscale(36) }}</height>
            <orientation>horizontal</orientation>
            <itemgap>12</itemgap>
            <align>left</align>
            <usecontrolcoords>true</usecontrolcoords>
            <control type="button">
                <visible>!String.IsEmpty(Window.Property(info.content_rating))</visible>
                <enable>false</enable>
                <width>auto</width>
                <height>{{ vscale(32) }}</height>
                <font>font10</font>
                <align>center</align>
                <aligny>center</aligny>
                <textcolor>{{ theme.colors.text }}</textcolor>
                <disabledcolor>{{ theme.colors.text }}</disabledcolor>
                <textoffsetx>14</textoffsetx>
                <texturefocus border="22">{{ theme.modern.assets.chip_idle }}</texturefocus>
                <texturenofocus border="22">{{ theme.modern.assets.chip_idle }}</texturenofocus>
                <label>$INFO[Window.Property(info.content_rating)]</label>
            </control>
            <control type="button">
                <visible>!String.IsEmpty(Window.Property(info.play_method))</visible>
                <enable>false</enable>
                <width>auto</width>
                <height>{{ vscale(32) }}</height>
                <font>font10</font>
                <align>center</align>
                <aligny>center</aligny>
                <textcolor>{{ theme.colors.accent }}</textcolor>
                <disabledcolor>{{ theme.colors.accent }}</disabledcolor>
                <textoffsetx>14</textoffsetx>
                <texturefocus border="22">{{ theme.modern.assets.chip_selected }}</texturefocus>
                <texturenofocus border="22">{{ theme.modern.assets.chip_selected }}</texturenofocus>
                <label>$INFO[Window.Property(info.play_method)]</label>
            </control>
            <control type="label">
                <visible>!String.IsEmpty(Window.Property(info.meta))</visible>
                <width max="820">auto</width>
                <height>{{ vscale(32) }}</height>
                <font>font10</font>
                <align>left</align>
                <aligny>center</aligny>
                <textcolor>{{ theme.colors.text_muted }}</textcolor>
                <label>$INFO[Window.Property(info.meta)]</label>
            </control>
        </control>

        <!-- Spoiler-aware Plot Synopsis -->
        <control type="textbox">
            <visible>!String.IsEmpty(Window.Property(info.summary))</visible>
            <posx>0</posx>
            <posy>{{ vscale(164) }}</posy>
            <width>{{ text_w }}</width>
            <height>{{ vscale(92) }}</height>
            <font>font10</font>
            <align>left</align>
            <textcolor>{{ theme.colors.text_muted }}</textcolor>
            <label>$INFO[Window.Property(info.summary)]</label>
        </control>
    </control>
    {% endwith %}

    <!-- Right Clock & Finish Time -->
    <control type="group">
        <posx>1410</posx>
        <posy>{{ vscale(44) }}</posy>
        <width>320</width>
        <height>{{ vscale(120) }}</height>
        <control type="label">
            <posx>0</posx>
            <posy>0</posy>
            <width>320</width>
            <height>{{ vscale(44) }}</height>
            <font>font14</font>
            <align>right</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.text }}</textcolor>
            <label>[B]$INFO[System.Time][/B]</label>
        </control>
        <control type="label">
            <visible>!String.IsEmpty(Window.Property(media.show_ends)) + !String.IsEmpty(Window.Property(direct.play))</visible>
            <posx>0</posx>
            <posy>{{ vscale(48) }}</posy>
            <width>320</width>
            <height>{{ vscale(32) }}</height>
            <font>font10</font>
            <align>right</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.text_muted }}</textcolor>
            <label>$INFO[Window.Property(time.ends_label)] $INFO[Player.FinishTime($INFO[Window.Property(time.fmt.ends)])]</label>
        </control>
        <control type="label">
            <visible>!String.IsEmpty(Window.Property(media.show_ends)) + String.IsEmpty(Window.Property(direct.play))</visible>
            <posx>0</posx>
            <posy>{{ vscale(48) }}</posy>
            <width>320</width>
            <height>{{ vscale(32) }}</height>
            <font>font10</font>
            <align>right</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.text_muted }}</textcolor>
            <label>$INFO[Window.Property(time.ends_label)] $INFO[Window.Property(time.end)]</label>
        </control>
    </control>

    <!-- Bottom Progress Bar & Elapsed / Remaining Times -->
    <control type="group">
        <posx>48</posx>
        <posy>{{ vscale(320) }}</posy>
        <width>1680</width>
        <height>{{ vscale(56) }}</height>
        <control type="progress">
            <posx>0</posx>
            <posy>0</posy>
            <width>1680</width>
            <height>{{ vscale(theme.modern.timeline_height) }}</height>
            <texturebg border="6">{{ theme.modern.assets.timeline_track }}</texturebg>
            <lefttexture>-</lefttexture>
            <midtexture>{{ theme.modern.assets.timeline_fill }}</midtexture>
            <righttexture>-</righttexture>
            <overlaytexture>-</overlaytexture>
            <info>Player.Progress</info>
        </control>
        <control type="label">
            <visible>!String.IsEmpty(Window.Property(direct.play))</visible>
            <posx>0</posx>
            <posy>{{ vscale(18) }}</posy>
            <width>400</width>
            <height>{{ vscale(34) }}</height>
            <font>font12</font>
            <align>left</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.text }}</textcolor>
            <label>$INFO[Player.Time($INFO[Window.Property(time.fmt)])]</label>
        </control>
        <control type="label">
            <visible>String.IsEmpty(Window.Property(direct.play))</visible>
            <posx>0</posx>
            <posy>{{ vscale(18) }}</posy>
            <width>400</width>
            <height>{{ vscale(34) }}</height>
            <font>font12</font>
            <align>left</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.text }}</textcolor>
            <label>$INFO[Window.Property(time.current)]</label>
        </control>
        <control type="label">
            <visible>!String.IsEmpty(Window.Property(direct.play))</visible>
            <posx>1280</posx>
            <posy>{{ vscale(18) }}</posy>
            <width>400</width>
            <height>{{ vscale(34) }}</height>
            <font>font12</font>
            <align>right</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.text_muted }}</textcolor>
            <label>-$INFO[Player.TimeRemaining($INFO[Window.Property(time.fmt)])]$INFO[Window.Property(time.add)]</label>
        </control>
        <control type="label">
            <visible>String.IsEmpty(Window.Property(direct.play))</visible>
            <posx>1280</posx>
            <posy>{{ vscale(18) }}</posy>
            <width>400</width>
            <height>{{ vscale(34) }}</height>
            <font>font12</font>
            <align>right</align>
            <aligny>center</aligny>
            <textcolor>{{ theme.colors.text_muted }}</textcolor>
            <label>-$INFO[Window.Property(time.left)]</label>
        </control>
    </control>
</control>
