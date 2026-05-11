export class TabConfig {
  key: string = '';
  labelResource: Resource = $r('app.string.tab_multica');
  iconGlyph: string = '';
  url: string = '';

  constructor(key: string, labelResource: Resource, iconGlyph: string, url: string) {
    this.key = key;
    this.labelResource = labelResource;
    this.iconGlyph = iconGlyph;
    this.url = url;
  }
}

export const TAB_MULTICA: TabConfig = new TabConfig(
  'multica',
  $r('app.string.tab_multica'),
  'M',
  'about:blank'
);

export const TAB_CLOUDCLI: TabConfig = new TabConfig(
  'cloudcli',
  $r('app.string.tab_cloudcli'),
  'C',
  'about:blank'
);

export const TABS: TabConfig[] = [TAB_MULTICA, TAB_CLOUDCLI];
