import { Box } from '@mantine/core';
import { useEffect, useState } from 'react';
import { IconProp } from '@fortawesome/fontawesome-svg-core';
import { useNuiEvent } from '../../../hooks/useNuiEvent';
import { fetchNui } from '../../../utils/fetchNui';
import { isIconUrl } from '../../../utils/isIconUrl';
import ScaleFade from '../../../transitions/ScaleFade';
import type { RadialMenuItem } from '../../../typings';
import { useLocales } from '../../../providers/LocaleProvider';
import LibIcon from '../../../components/LibIcon';

const PAGE_ITEMS = 6;

// honeycomb slots around the centre hub — clockwise from top. Diamonds interlock on this lattice.
const SLOTS = [
  { x: 0, y: -138 }, // top
  { x: 74, y: -69 }, // upper-right
  { x: 74, y: 69 }, // lower-right
  { x: 0, y: 138 }, // bottom
  { x: -74, y: 69 }, // lower-left
  { x: -74, y: -69 }, // upper-left
];

const RadialMenu: React.FC = () => {
  const { locale } = useLocales();
  const [visible, setVisible] = useState(false);
  const [menuItems, setMenuItems] = useState<RadialMenuItem[]>([]);
  const [menu, setMenu] = useState<{ items: RadialMenuItem[]; sub?: boolean; page: number }>({
    items: [],
    sub: false,
    page: 1,
  });

  const changePage = async (increment?: boolean) => {
    setVisible(false);

    const didTransition: boolean = await fetchNui('radialTransition');

    if (!didTransition) return;

    setVisible(true);
    setMenu({ ...menu, page: increment ? menu.page + 1 : menu.page - 1 });
  };

  useEffect(() => {
    if (menu.items.length <= PAGE_ITEMS) return setMenuItems(menu.items);
    const items = menu.items.slice(
      PAGE_ITEMS * (menu.page - 1) - (menu.page - 1),
      PAGE_ITEMS * menu.page - menu.page + 1
    );
    if (PAGE_ITEMS * menu.page - menu.page + 1 < menu.items.length) {
      items[items.length - 1] = { icon: 'ellipsis-h', label: locale.ui.more, isMore: true };
    }
    setMenuItems(items);
  }, [menu.items, menu.page]);

  useNuiEvent('openRadialMenu', async (data: { items: RadialMenuItem[]; sub?: boolean; option?: string } | false) => {
    if (!data) return setVisible(false);
    let initialPage = 1;
    if (data.option) {
      data.items.findIndex(
        (item, index) => item.menu == data.option && (initialPage = Math.floor(index / PAGE_ITEMS) + 1)
      );
    }
    setMenu({ ...data, page: initialPage });
    setVisible(true);
  });

  useNuiEvent('refreshItems', (data: RadialMenuItem[]) => {
    setMenu({ ...menu, items: data });
  });

  const isBack = !!menu.sub || menu.page > 1;

  const closeOrBack = async () => {
    if (menu.page > 1) await changePage();
    else if (menu.sub) fetchNui('radialBack');
    else {
      setVisible(false);
      fetchNui('radialClose');
    }
  };

  return (
    <Box
      style={{ position: 'absolute', top: '50%', left: '50%', transform: 'translate(-50%, -50%)' }}
      onContextMenu={async () => {
        if (menu.page > 1) await changePage();
        else if (menu.sub) fetchNui('radialBack');
      }}
    >
      <ScaleFade visible={visible}>
        <div style={{ position: 'relative', width: 300, height: 430 }}>
          {menuItems.map((item, index) => {
            const slot = SLOTS[index % SLOTS.length];
            return (
              <div
                key={index}
                className="echo-rad-slot"
                style={{ transform: `translate(calc(-50% + ${slot.x}px), calc(-50% + ${slot.y}px))` }}
              >
                <div
                  className="echo-dia"
                  onClick={async () => {
                    const clickIndex =
                      menu.page === 1 ? index : PAGE_ITEMS * (menu.page - 1) - (menu.page - 1) + index;
                    if (!item.isMore) fetchNui('radialClick', clickIndex);
                    else await changePage(true);
                  }}
                >
                  <div className="echo-dia-in">
                    <span className="echo-dia-ic">
                      {typeof item.icon === 'string' && isIconUrl(item.icon) ? (
                        <img src={item.icon} alt={item.label} />
                      ) : (
                        <LibIcon icon={item.icon as IconProp} fixedWidth />
                      )}
                    </span>
                    <span className="echo-dia-lbl">{item.label}</span>
                  </div>
                </div>
              </div>
            );
          })}

          {/* centre hub — red ✕ close at the top level, accent back-arrow in a sub/paged menu */}
          <div className="echo-rad-slot" style={{ transform: 'translate(-50%, -50%)' }}>
            <div className={`echo-dia ${isBack ? 'echo-hub' : 'echo-hub-exit'}`} onClick={closeOrBack}>
              <div className="echo-dia-in">
                <span className="echo-dia-ic">
                  <LibIcon icon={isBack ? 'arrow-rotate-left' : 'xmark'} fixedWidth />
                </span>
              </div>
            </div>
          </div>
        </div>
      </ScaleFade>
    </Box>
  );
};

export default RadialMenu;
