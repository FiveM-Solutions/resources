import { ActionIcon, Button, Divider, Drawer, Stack, Tooltip } from '@mantine/core';
import { debugAlert } from './debug/alert';
import { debugContext } from './debug/context';
import { debugInput } from './debug/input';
import { debugMenu } from './debug/menu';
import { debugCustomNotification } from './debug/notification';
import { debugCircleProgressbar, debugProgressbar } from './debug/progress';
import { debugTextUI } from './debug/textui';
import { debugSkillCheck } from './debug/skillcheck';
import { useEffect, useState } from 'react';
import { debugRadial } from './debug/radial';
import LibIcon from '../../components/LibIcon';

// LAB: `localhost:3000/?open=context` (etc.) auto-opens a component so it can be screenshotted while
// tuning the Echo theme. `?open=gallery` opens the non-modal set together.
const OPENERS: Record<string, () => void> = {
  input: debugInput,
  alert: debugAlert,
  context: debugContext,
  list: debugMenu,
  radial: debugRadial,
  notify: debugCustomNotification,
  progress: debugProgressbar,
  circle: debugCircleProgressbar,
  textui: debugTextUI,
  skillcheck: debugSkillCheck,
};

const Dev: React.FC = () => {
  const [opened, setOpened] = useState(false);

  useEffect(() => {
    const which = new URLSearchParams(window.location.search).get('open');
    if (!which) return;
    const t = setTimeout(() => {
      if (which === 'gallery') {
        [debugContext, debugCustomNotification, debugProgressbar, debugTextUI].forEach((f) => f());
      } else {
        OPENERS[which]?.();
      }
    }, 300);
    return () => clearTimeout(t);
  }, []);

  return (
    <>
      <Tooltip label="Developer drawer" position="bottom">
        <ActionIcon
          onClick={() => setOpened(true)}
          radius="xl"
          variant="filled"
          color="orange"
          sx={{ position: 'absolute', bottom: 0, right: 0, width: 50, height: 50 }}
          size="xl"
          mr={50}
          mb={50}
        >
          <LibIcon icon="wrench" fontSize={24} />
        </ActionIcon>
      </Tooltip>

      <Drawer position="left" onClose={() => setOpened(false)} opened={opened} title="Developer drawer" padding="xl">
        <Stack>
          <Divider />
          <Button fullWidth onClick={() => debugInput()}>
            Open input dialog
          </Button>
          <Button fullWidth onClick={() => debugAlert()}>
            Open alert dialog
          </Button>
          <Divider />
          <Button fullWidth onClick={() => debugContext()}>
            Open context menu
          </Button>
          <Button fullWidth onClick={() => debugMenu()}>
            Open list menu
          </Button>
          <Button fullWidth onClick={() => debugRadial()}>
            Open radial menu
          </Button>
          <Divider />
          <Button fullWidth onClick={() => debugCustomNotification()}>
            Send notification
          </Button>
          <Divider />
          <Button fullWidth onClick={() => debugProgressbar()}>
            Activate progress bar
          </Button>
          <Button fullWidth onClick={() => debugCircleProgressbar()}>
            Activate progress circle
          </Button>
          <Divider />
          <Button fullWidth onClick={() => debugTextUI()}>
            Show TextUI
          </Button>
          <Divider />
          <Button fullWidth onClick={() => debugSkillCheck()}>
            Run skill check
          </Button>
        </Stack>
      </Drawer>
    </>
  );
};

export default Dev;
