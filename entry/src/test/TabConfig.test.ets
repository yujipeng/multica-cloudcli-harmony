import { describe, it, expect } from '@ohos/hypium';
import { TABS, TAB_MULTICA, TAB_CLOUDCLI } from '../../main/ets/common/TabConfig';

export default function tabConfigTest() {
  describe('TabConfig', () => {
    it('exposes_two_tabs_in_order', 0, () => {
      expect(TABS.length).assertEqual(2);
      expect(TABS[0].key).assertEqual(TAB_MULTICA.key);
      expect(TABS[1].key).assertEqual(TAB_CLOUDCLI.key);
    });

    it('keys_are_unique', 0, () => {
      expect(TAB_MULTICA.key).assertEqual('multica');
      expect(TAB_CLOUDCLI.key).assertEqual('cloudcli');
    });
  });
}
