{% if core.layout == "modern" %}
<!-- Modern Poster item layout (210x312) - uses hub_id variable -->
<itemlayout width="246" condition="String.IsEqual(Window.Property(hub.display.{{ hub_id }}),poster)">
    <control type="group">
        <posx>20</posx>
        <posy>{{ vscale(24) }}</posy>
        <control type="group">
            <posx>0</posx>
            <posy>0</posy>
            <control type="group">
                <visible>!String.IsEmpty(ListItem.Property(is.end))</visible>
                <control type="image">
                    <posx>0</posx>
                    <posy>0</posy>
                    <width>210</width>
                    <height>{{ vscale(312) }}</height>
                    <texture diffuse="{{ theme.modern.masks.poster }}" colordiffuse="{{ theme.colors.surface }}">script.plex/white-square.png</texture>
                </control>
                <control type="image">
                    <visible>String.IsEmpty(ListItem.Property(is.updating))</visible>
                    <posx>78</posx>
                    <posy>{{ vscale(112) }}</posy>
                    <width>54</width>
                    <height>{{ vscale(88) }}</height>
                    <texture colordiffuse="{{ theme.colors.text_muted }}">script.plex/indicators/chevron-white.png</texture>
                </control>
                <control type="image">
                    <visible>!String.IsEmpty(ListItem.Property(is.updating))</visible>
                    <posx>49</posx>
                    <posy>{{ vscale(100) }}</posy>
                    <width>112</width>
                    <height>{{ vscale(112) }}</height>
                    <texture>script.plex/home/busy.gif</texture>
                </control>
            </control>
            <control type="image">
                <posx>0</posx>
                <posy>0</posy>
                <width>210</width>
                <height>{{ vscale(312) }}</height>
                <texture diffuse="{{ theme.modern.masks.poster }}">$INFO[ListItem.Property(thumb.fallback)]</texture>
                <aspectratio>scale</aspectratio>
            </control>
            <control type="image">
                <posx>0</posx>
                <posy>0</posy>
                <width>210</width>
                <height>{{ vscale(312) }}</height>
                <texture diffuse="{{ theme.modern.masks.poster }}" background="true">$INFO[ListItem.Thumb]</texture>
                <aspectratio>scale</aspectratio>
            </control>
            <control type="group">
                <visible>!String.IsEmpty(ListItem.Property(progress))</visible>
                <posx>10</posx>
                <posy>{{ vscale(294) }}</posy>
                <control type="image">
                    <posx>0</posx>
                    <posy>0</posy>
                    <width>190</width>
                    <height>{{ vscale(8) }}</height>
                    <texture border="4">script.plex/white-square-rounded-4r.png</texture>
                    <colordiffuse>{{ theme.colors.progress_track }}</colordiffuse>
                </control>
                <control type="image">
                    <posx>0</posx>
                    <posy>1</posy>
                    <width>190</width>
                    <height>{{ vscale(6) }}</height>
                    <texture>$INFO[ListItem.Property(progress)]</texture>
                    <colordiffuse>{{ theme.colors.progress }}</colordiffuse>
                </control>
            </control>
            <control type="label">
                <scroll>false</scroll>
                <posx>0</posx>
                <posy>{{ vscale(320) }}</posy>
                <width>210</width>
                <height>{{ vscale(30) }}</height>
                <font>font10</font>
                <align>left</align>
                <textcolor>{{ theme.colors.text }}</textcolor>
                <label>$INFO[ListItem.Label]</label>
            </control>
            <control type="label">
                <scroll>false</scroll>
                <visible>!String.IsEmpty(Window.Property(hub.text2lines.{{ hub_id }}))</visible>
                <posx>0</posx>
                <posy>{{ vscale(346) }}</posy>
                <width>210</width>
                <height>{{ vscale(28) }}</height>
                <font>font10</font>
                <align>left</align>
                <textcolor>{{ theme.colors.text_muted }}</textcolor>
                <label>$INFO[ListItem.Label2]</label>
            </control>
            {% include "includes/watched_indicator.xml.tpl" with xoff=206 & uw_size=40 & with_count=True & scale="small" %}
        </control>
    </control>
</itemlayout>
{% else %}
<!-- Poster item layout (244x361) - uses hub_id variable -->
<itemlayout width="287" condition="String.IsEqual(Window.Property(hub.display.{{ hub_id }}),poster)">
    <control type="group">
        <posx>55</posx>
        <posy>{{ vscale(72) }}</posy>
        <control type="group">
            <posx>5</posx>
            <posy>5</posy>
            <control type="group">
                <visible>!String.IsEmpty(ListItem.Property(is.end))</visible>
                <control type="image">
                    <posx>0</posx>
                    <posy>0</posy>
                    <width>244</width>
                    <height>{{ vscale(361) }}</height>
                    <texture colordiffuse="FF404040">script.plex/white-square.png</texture>
                </control>
                <control type="image">
                    <visible>String.IsEmpty(ListItem.Property(is.updating))</visible>
                    <posx>91.5</posx>
                    <posy>{{ vscale(130.5) }}</posy>
                    <width>61</width>
                    <height>{{ vscale(100) }}</height>
                    <texture colordiffuse="40000000">script.plex/indicators/chevron-white.png</texture>
                </control>
                <control type="image">
                    <visible>!String.IsEmpty(ListItem.Property(is.updating))</visible>
                    <posx>58</posx>
                    <posy>{{ vscale(116.5) }}</posy>
                    <width>128</width>
                    <height>{{ vscale(128) }}</height>
                    <texture>script.plex/home/busy.gif</texture>
                </control>
            </control>
            <control type="image">
                <posx>0</posx>
                <posy>0</posy>
                <width>244</width>
                <height>{{ vscale(361) }}</height>
                <texture>$INFO[ListItem.Property(thumb.fallback)]</texture>
            </control>
            <control type="image">
                <posx>0</posx>
                <posy>0</posy>
                <width>244</width>
                <height>{{ vscale(361) }}</height>
                <texture background="true">$INFO[ListItem.Thumb]</texture>
                <aspectratio>scale</aspectratio>
            </control>
            <control type="group">
                <visible>!String.IsEmpty(ListItem.Property(progress))</visible>
                <posx>0</posx>
                <posy>{{ vscale(351) }}</posy>
                <control type="image">
                    <posx>0</posx>
                    <posy>0</posy>
                    <width>244</width>
                    <height>{{ vscale(10) }}</height>
                    <texture>script.plex/white-square.png</texture>
                    <colordiffuse>{{ theme.colors.progress_track }}</colordiffuse>
                </control>
                <control type="image">
                    <posx>0</posx>
                    <posy>1</posy>
                    <width>244</width>
                    <height>{{ vscale(8) }}</height>
                    <texture>$INFO[ListItem.Property(progress)]</texture>
                    <colordiffuse>{{ theme.colors.progress }}</colordiffuse>
                </control>
            </control>
            <control type="label">
                <scroll>false</scroll>
                <posx>0</posx>
                <posy>{{ vscale(371) }}</posy>
                <width>244</width>
                <height>{{ vscale(35) }}</height>
                <font>font10</font>
                <align>center</align>
                <textcolor>{{ theme.colors.text }}</textcolor>
                <label>$INFO[ListItem.Label]</label>
            </control>
            <control type="label">
                <scroll>false</scroll>
                <visible>!String.IsEmpty(Window.Property(hub.text2lines.{{ hub_id }}))</visible>
                <posx>0</posx>
                <posy>{{ vscale(398) }}</posy>
                <width>244</width>
                <height>{{ vscale(35) }}</height>
                <font>font10</font>
                <align>center</align>
                <textcolor>{{ theme.colors.text_muted }}</textcolor>
                <label>$INFO[ListItem.Label2]</label>
            </control>
            {% include "includes/watched_indicator.xml.tpl" with xoff=244 & uw_size=48 & with_count=True & scale="medium" %}
        </control>
    </control>
</itemlayout>
{% endif %}
