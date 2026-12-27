import React from 'react';
import { Box, createStyles, Text } from '@mantine/core';
import { useNuiEvent } from '../../hooks/useNuiEvent';
import { fetchNui } from '../../utils/fetchNui';
import ScaleFade from '../../transitions/ScaleFade';
import type { ProgressbarProps } from '../../typings';

const useStyles = createStyles((theme) => ({
  wrapper: {
    width: '100%',
    height: '20%',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    bottom: 0,
    position: 'absolute',
  },
  // Echo glass pill: label on top, thin purple bar underneath (matches the lab)
  container: {
    width: 380,
    padding: '11px 15px 13px',
    borderRadius: 14,
    background: 'linear-gradient(180deg, rgba(28,22,44,0.94), rgba(18,14,30,0.96))',
    boxShadow: `inset 0 1px 0 rgba(255,255,255,0.08), inset 3px 0 0 ${theme.fn.primaryColor()}, 0 18px 40px -18px rgba(0,0,0,0.85)`,
  },
  label: {
    fontSize: 13,
    fontWeight: 600,
    color: '#fff',
    marginBottom: 9,
    textOverflow: 'ellipsis',
    overflow: 'hidden',
    whiteSpace: 'nowrap',
    textShadow: '0 1px 4px rgba(0,0,0,0.5)',
  },
  track: {
    height: 8,
    borderRadius: 99,
    background: 'rgba(255,255,255,0.1)',
    overflow: 'hidden',
  },
  bar: {
    height: '100%',
    borderRadius: 99,
    background: `linear-gradient(90deg, ${theme.fn.lighten(theme.fn.primaryColor(), 0.18)}, ${theme.fn.primaryColor()})`,
  },
}));

const Progressbar: React.FC = () => {
  const { classes } = useStyles();
  const [visible, setVisible] = React.useState(false);
  const [label, setLabel] = React.useState('');
  const [duration, setDuration] = React.useState(0);

  useNuiEvent('progressCancel', () => setVisible(false));

  useNuiEvent<ProgressbarProps>('progress', (data) => {
    setVisible(true);
    setLabel(data.label);
    setDuration(data.duration);
  });

  return (
    <>
      <Box className={classes.wrapper}>
        <ScaleFade visible={visible} onExitComplete={() => fetchNui('progressComplete')}>
          <Box className={classes.container}>
            <Text className={classes.label}>{label}</Text>
            <Box className={classes.track}>
              <Box
                className={classes.bar}
                onAnimationEnd={() => setVisible(false)}
                sx={{
                  animation: 'progress-bar linear',
                  animationDuration: `${duration}ms`,
                }}
              />
            </Box>
          </Box>
        </ScaleFade>
      </Box>
    </>
  );
};

export default Progressbar;
