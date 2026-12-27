import { Panel } from "../../components/Panel";
import BoilerPlate from "../../components/AppBoilerPlate";
import Exe_Apartment from "../../components/Apps/Exe/Apartment";
import { useEffect } from "react";
import { useVisibility } from "../../hooks/useVisibility";
import { fetchNui } from "../../utils/fetchNui";
import { isEnvBrowser } from "../../utils/misc";

export const Home: React.FC = () => {
  const { visible, setVisible } = useVisibility();

  useEffect(() => {
    if (!visible) return;
    const keyHandler = (e: KeyboardEvent) => {
      if (!isEnvBrowser() && ["Escape"].includes(e.code)) {
        fetchNui("nui:hideFrame", true, true);
        setVisible(false);
      }
    };
    window.addEventListener("keydown", keyHandler);
    return () => window.removeEventListener("keydown", keyHandler);
  }, [visible, setVisible]);

  return (
    <Panel>
      <div className="w-full h-full">
        <BoilerPlate>{<Exe_Apartment />}</BoilerPlate>
      </div>
    </Panel>
  );
};
