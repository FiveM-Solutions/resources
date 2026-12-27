import { useNuiEvent } from '../../../hooks/useNuiEvent';
import { Box, createStyles, Flex, Stack, Text } from '@mantine/core';
import { useEffect, useState } from 'react';
import { ContextMenuProps } from '../../../typings';
import ContextButton from './components/ContextButton';
import { fetchNui } from '../../../utils/fetchNui';
import ReactMarkdown from 'react-markdown';
import ScaleFade from '../../../transitions/ScaleFade';
import MarkdownComponents from '../../../config/MarkdownComponents';
import LibIcon from '../../../components/LibIcon';

const openMenu = (id: string | undefined) => {
  fetchNui<ContextMenuProps>('openContext', { id: id, back: true });
};

// Echo-original — ONE cohesive glass panel like the Echo phone/HUD (purple accent edge, soft glass,
// rounded, Inter, restrained). Distinct from stock ox_lib AND from Prism. Tune freely in the lab.
const useStyles = createStyles((theme) => ({
  // positioning lives on a wrapper OUTSIDE the ScaleFade — otherwise framer-motion's transform makes this
  // the containing block during the animation and the panel flashes at the top-left before snapping into place.
  wrapper: {
    position: 'fixed',
    top: '18%',
    right: '3%',
  },
  panel: {
    width: 360,
    borderRadius: 16,
    overflow: 'hidden',
    fontFamily: 'Inter, sans-serif',
    background: 'linear-gradient(180deg, rgba(28,22,44,0.9), rgba(18,14,30,0.92))',
    boxShadow: `inset 0 1px 0 ${theme.other.hairlineStrong}, inset 3px 0 0 ${theme.colors.echo[5]}, 0 24px 60px -20px rgba(0,0,0,0.85)`,
  },
  header: {
    display: 'flex',
    alignItems: 'center',
    gap: 10,
    padding: '15px 16px 13px',
    boxShadow: `inset 0 -1px 0 ${theme.other.hairline}`,
  },
  backBtn: {
    width: 30,
    height: 30,
    borderRadius: 9,
    display: 'grid',
    placeItems: 'center',
    color: theme.colors.dark[0],
    cursor: 'pointer',
    background: 'rgba(255,255,255,0.06)',
    '&:hover': { background: theme.fn.rgba(theme.colors.echo[5], 0.22) },
  },
  title: {
    flex: 1,
    minWidth: 0,
    fontSize: 16,
    fontWeight: 700,
    letterSpacing: '-0.01em',
    color: '#fff',
  },
  closeBtn: {
    width: 30,
    height: 30,
    borderRadius: 9,
    display: 'grid',
    placeItems: 'center',
    color: theme.colors.dark[1],
    cursor: 'pointer',
    background: 'rgba(255,255,255,0.06)',
    '&:hover': { background: 'rgba(255,255,255,0.12)', color: '#fff' },
  },
  body: {
    maxHeight: '56vh',
    overflowY: 'auto',
    scrollbarWidth: 'none',
    padding: 10,
    '&::-webkit-scrollbar': { display: 'none' },
  },
  buttonsFlexWrapper: { gap: 6 },
}));

const ContextMenu: React.FC = () => {
  const { classes } = useStyles();
  const [visible, setVisible] = useState(false);
  const [contextMenu, setContextMenu] = useState<ContextMenuProps>({
    title: '',
    options: { '': { description: '', metadata: [] } },
  });

  const closeContext = () => {
    if (contextMenu.canClose === false) return;
    setVisible(false);
    fetchNui('closeContext');
  };

  useEffect(() => {
    if (!visible) return;
    const keyHandler = (e: KeyboardEvent) => {
      if (['Escape'].includes(e.code)) closeContext();
    };
    window.addEventListener('keydown', keyHandler);
    return () => window.removeEventListener('keydown', keyHandler);
  }, [visible]);

  useNuiEvent('hideContext', () => setVisible(false));

  useNuiEvent<ContextMenuProps>('showContext', async (data) => {
    if (visible) {
      setVisible(false);
      await new Promise((resolve) => setTimeout(resolve, 100));
    }
    setContextMenu(data);
    setVisible(true);
  });

  return (
    <Box className={classes.wrapper}>
      <ScaleFade visible={visible}>
        <Box className={classes.panel}>
          <Flex className={classes.header}>
          {contextMenu.menu && (
            <Box className={classes.backBtn} onClick={() => openMenu(contextMenu.menu)}>
              <LibIcon icon="chevron-left" fontSize={14} />
            </Box>
          )}
          <Text className={classes.title}>
            <ReactMarkdown components={MarkdownComponents}>{contextMenu.title}</ReactMarkdown>
          </Text>
          <Box
            className={classes.closeBtn}
            onClick={closeContext}
            style={{ opacity: contextMenu.canClose === false ? 0.4 : 1, cursor: contextMenu.canClose === false ? 'default' : 'pointer' }}
          >
            <LibIcon icon="xmark" fontSize={15} />
          </Box>
        </Flex>
        <Box className={classes.body}>
          <Stack className={classes.buttonsFlexWrapper}>
            {Object.entries(contextMenu.options).map((option, index) => (
              <ContextButton option={option} key={`context-item-${index}`} />
            ))}
          </Stack>
        </Box>
        </Box>
      </ScaleFade>
    </Box>
  );
};

export default ContextMenu;
