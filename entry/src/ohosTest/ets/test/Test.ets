import { abilityDelegatorRegistry } from '@kit.TestKit';
import { Hypium } from '@ohos/hypium';
import testsuite from './List.test';

const abilityDelegator = abilityDelegatorRegistry.getAbilityDelegator();
const abilityDelegatorArguments = abilityDelegatorRegistry.getArguments();
Hypium.hypiumInit(abilityDelegator, abilityDelegatorArguments);
testsuite();
Hypium.hypiumStart(abilityDelegator, abilityDelegatorArguments);
