import classNames from "classnames";
import { isEnvBrowser } from "../../utils/misc";

export type PanelProps = {
  children: React.ReactNode;
};

export const Panel: React.FC<PanelProps> = ({ children }) => {
  return (
    <div
      className={classNames("w-full h-full flex", {
        "bg-dark/70": !isEnvBrowser(),
        "bg-dark": isEnvBrowser(),
      })}
    >
      <div className="w-2/3 h-5/6 m-auto">
        <div className="flex w-full h-full relative">{children}</div>
      </div>
    </div>
  );
};
