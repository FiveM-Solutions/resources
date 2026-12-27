import Notifications from './features/notifications/NotificationWrapper';
import CircleProgressbar from './features/progress/CircleProgressbar';
import Progressbar from './features/progress/Progressbar';
import TextUI from './features/textui/TextUI';
import InputDialog from './features/dialog/InputDialog';
import ContextMenu from './features/menu/context/ContextMenu';
import { useNuiEvent } from './hooks/useNuiEvent';
import { setClipboard } from './utils/setClipboard';
import { fetchNui } from './utils/fetchNui';
import AlertDialog from './features/dialog/AlertDialog';
import ListMenu from './features/menu/list';
import Dev from './features/dev';
import { isEnvBrowser } from './utils/misc';
import SkillCheck from './features/skillcheck';
import RadialMenu from './features/menu/radial';
import { theme } from './theme';
import { MantineProvider } from '@mantine/core';
import { useConfig } from './providers/ConfigProvider';
import { useEffect, useMemo } from 'react';
import { applyAccentVars, buildAccentTuple, DEFAULT_ACCENT } from './utils/accent';

const App: React.FC = () => {
  const { config } = useConfig();
  const accent = config?.accentColor || DEFAULT_ACCENT;

  // one hex drives both worlds: bespoke Echo CSS vars + the generated Mantine ramp
  useEffect(() => applyAccentVars(accent), [accent]);
  const echoTheme = useMemo(
    () => ({
      ...theme,
      primaryColor: 'echo',
      primaryShade: 5 as const,
      colors: { ...theme.colors, echo: buildAccentTuple(accent) },
    }),
    [accent]
  );

  useNuiEvent('setClipboard', (data: string) => {
    setClipboard(data);
  });

  fetchNui('init');

  return (
    <MantineProvider withNormalizeCSS withGlobalStyles theme={echoTheme}>
      <Progressbar />
      <CircleProgressbar />
      <Notifications />
      <TextUI />
      <InputDialog />
      <AlertDialog />
      <ContextMenu />
      <ListMenu />
      <RadialMenu />
      <SkillCheck />
      {isEnvBrowser() && <Dev />}
    </MantineProvider>
  );
};

export default App;
