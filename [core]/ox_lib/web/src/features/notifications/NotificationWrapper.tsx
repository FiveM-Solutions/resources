import { useNuiEvent } from '../../hooks/useNuiEvent';
import { toast, Toaster } from 'react-hot-toast';
import ReactMarkdown from 'react-markdown';
import { Box, createStyles, Group, keyframes, Stack, Text, ThemeIcon } from '@mantine/core';
import React from 'react';
import tinycolor from 'tinycolor2';
import type { NotificationProps } from '../../typings';
import MarkdownComponents from '../../config/MarkdownComponents';
import LibIcon from '../../components/LibIcon';

const useStyles = createStyles((theme) => ({
  container: {
    width: 300,
    height: 'fit-content',
    // Echo glass toast — violet-black, hairline top edge (the coloured left edge is added per-type inline)
    background: 'linear-gradient(180deg, rgba(28,22,44,0.96), rgba(18,14,30,0.97))',
    color: theme.colors.dark[0],
    padding: 12,
    borderRadius: 14,
    fontFamily: 'Inter',
  },
  title: {
    fontWeight: 700,
    color: '#fff',
    lineHeight: 'normal',
  },
  description: {
    fontSize: 12,
    color: 'rgba(233,229,242,0.72)',
    fontFamily: 'Inter',
    lineHeight: 'normal',
  },
  descriptionOnly: {
    fontSize: 14,
    fontWeight: 600,
    color: '#fff',
    fontFamily: 'Inter',
    lineHeight: 'normal',
  },
}));

const createAnimation = (from: string, to: string, visible: boolean) => keyframes({
  from: {
    opacity: visible ? 0 : 1,
    transform: `translate${from}`,
  },
  to: {
    opacity: visible ? 1 : 0,
    transform: `translate${to}`,
  },
});

const getAnimation = (visible: boolean, position: string) => {
  const animationOptions = visible ? '0.2s ease-out forwards' : '0.4s ease-in forwards'
  let animation: { from: string; to: string };

  if (visible) {
    animation = position.includes('bottom') ? { from: 'Y(30px)', to: 'Y(0px)' } : { from: 'Y(-30px)', to:'Y(0px)' };
  } else {
    if (position.includes('right')) {
      animation = { from: 'X(0px)', to: 'X(100%)' }
    } else if (position.includes('left')) {
      animation = { from: 'X(0px)', to: 'X(-100%)' };
    } else if (position === 'top-center') {
      animation = { from: 'Y(0px)', to: 'Y(-100%)' };
    } else if (position === 'bottom-center') {
      animation = { from: 'Y(0px)', to: 'Y(100%)' };
    } else {
      animation = { from: 'X(0px)', to: 'X(100%)' };
    }
  }

  return `${createAnimation(animation.from, animation.to, visible)} ${animationOptions}`
};

const Notifications: React.FC = () => {
  const { classes } = useStyles();

  useNuiEvent<NotificationProps>('notify', (data) => {
    if (!data.title && !data.description) return;

    const toastId = data.id?.toString();
    const duration = data.duration || 3000;

    let iconColor: string;
    let position = data.position || 'top-right';

    data.showDuration = data.showDuration !== undefined ? data.showDuration : true;

    // Backwards compat with old notifications
    switch (position) {
      case 'top':
        position = 'top-center';
        break;
      case 'bottom':
        position = 'bottom-center';
        break;
    }

    if (!data.icon) {
      switch (data.type) {
        case 'error':
          data.icon = 'circle-xmark';
          break;
        case 'success':
          data.icon = 'circle-check';
          break;
        case 'warning':
          data.icon = 'circle-exclamation';
          break;
        default:
          data.icon = 'circle-info';
          break;
      }
    }

    // Echo: coloured left edge per type (green / red / amber / accent-purple)
    let edgeColor: string;
    if (!data.iconColor) {
      switch (data.type) {
        case 'error':
          iconColor = 'red.6';
          edgeColor = '#f87171';
          break;
        case 'success':
          iconColor = 'teal.6';
          edgeColor = '#4ade80';
          break;
        case 'warning':
          iconColor = 'yellow.6';
          edgeColor = '#f5c05d';
          break;
        default:
          iconColor = 'echo.5'; // info → the server accent, not stock blue
          edgeColor = 'var(--accent)';
          break;
      }
    } else {
      iconColor = tinycolor(data.iconColor).toRgbString();
      edgeColor = iconColor;
    }

    toast.custom(
      (t) => (
        <Box
          sx={{
            animation: getAnimation(t.visible, position),
            boxShadow: `inset 3px 0 0 ${edgeColor}, inset 0 1px 0 rgba(255,255,255,0.08), 0 18px 40px -18px rgba(0,0,0,0.85)`,
            ...data.style,
          }}
          className={`${classes.container}`}
        >
          <Group noWrap spacing={12}>
            {data.icon && (
              <>
                {/* Echo lab toast icon: a solid filled colour disc + white glyph, no duration ring */}
                <ThemeIcon
                  color={iconColor}
                  radius="xl"
                  size={32}
                  variant="filled"
                  style={{ alignSelf: !data.alignIcon || data.alignIcon === 'center' ? 'center' : 'start' }}
                >
                  <LibIcon icon={data.icon} fixedWidth color="#fff" animation={data.iconAnimation} />
                </ThemeIcon>
              </>
            )}
            <Stack spacing={0}>
              {data.title && <Text className={classes.title}>{data.title}</Text>}
              {data.description && (
                <ReactMarkdown
                  components={MarkdownComponents}
                  className={`${!data.title ? classes.descriptionOnly : classes.description} description`}
                >
                  {data.description}
                </ReactMarkdown>
              )}
            </Stack>
          </Group>
        </Box>
      ),
      {
        id: toastId,
        duration: duration,
        position: position,
      }
    );
  });

  return <Toaster />;
};

export default Notifications;
