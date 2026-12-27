import useData from "../../../../../hooks/useData";
import useLocales from "../../../../../hooks/useLocales";
import { getDateTimeDifference } from "../../../../../utils/misc";
import { fetchNui } from "../../../../../utils/fetchNui";
import { BiSolidCctv } from "react-icons/bi";
import { useRef, useState } from "react";
import { IoInfiniteSharp } from "react-icons/io5";
import { FaLocationDot } from "react-icons/fa6";
import classNames from "classnames";
import { GrCheckbox, GrCheckboxSelected } from "react-icons/gr";

export const RoomDetail: React.FC = () => {
  const [isLoading, setIsLoading] = useState<boolean>(false);
  const { locale } = useLocales();
  const { inRoom, wallColors } = useData();
  const permRef = useRef<HTMLInputElement>(null);

  const timediff = getDateTimeDifference(inRoom.due_date);
  const strTimediff = timediff.days + "d" + " " + timediff.hours + "h";

  const [isOpenColorMenu, setColorMenuVisible] = useState<boolean>(false);

  const handleChangeWallColor = async (
    e: React.MouseEvent<HTMLButtonElement>
  ) => {
    e.preventDefault();
    if (isLoading) return;
    setIsLoading(true);
    if (inRoom.authorized) {
      const color = e.currentTarget.getAttribute("data-id");
      const result = await fetchNui("nui:changeRoomWallColor", color);
      if (result) setIsLoading(false);
    }
  };

  const handleExitRoom = async (e: React.MouseEvent<HTMLButtonElement>) => {
    e.preventDefault();
    if (isLoading) return;
    setIsLoading(true);
    if (inRoom.owner) {
      const response = await fetchNui("nui:exitRoom");
      if (response) setIsLoading(false);
    }
  };

  const handleGivePermUser = async (e: React.MouseEvent<HTMLButtonElement>) => {
    e.preventDefault();
    if (isLoading) return;
    setIsLoading(true);
    if (inRoom.owner) {
      const targetId = permRef.current?.value;
      if (targetId) {
        const response = await fetchNui("nui:givePermUser", targetId, true);
        if (response) setIsLoading(false);
      }
    }
  };

  const handleDeletePermUser = async (
    e: React.MouseEvent<HTMLButtonElement>
  ) => {
    e.preventDefault();
    if (isLoading) return;
    setIsLoading(true);
    if (inRoom.owner) {
      const targetId = e.currentTarget.getAttribute("data-user");
      if (targetId) {
        const response = await fetchNui("nui:deletePermUser", targetId, true);
        if (response) setIsLoading(false);
      }
    }
  };

  const handleAuthorizeUser = async (
    e: React.MouseEvent<HTMLButtonElement>
  ) => {
    e.preventDefault();
    if (isLoading) return;
    setIsLoading(true);
    if (inRoom.owner) {
      const targetId = e.currentTarget.getAttribute("data-user");
      if (targetId) {
        const response = await fetchNui("nui:authorizeUser", targetId, true);
        if (response) setIsLoading(false);
      }
    }
  };

  const handleUpdateLights = async (e: React.MouseEvent<HTMLButtonElement>) => {
    e.preventDefault();
    if (isLoading) return;
    setIsLoading(true);
    if (inRoom.owner) {
      const response = await fetchNui(
        "nui:updateRoomLights",
        !inRoom.options.lights,
        true
      );
      if (response) {
        setTimeout(() => {
          setIsLoading(false);
        }, 2000);
      }
    }
  };

  const handleClickFurniture = (e: React.MouseEvent<HTMLButtonElement>) => {
    e.preventDefault();
    fetchNui("nui:openDecorationMode", null, true);
  };

  const handlOpenCameras = (e: React.MouseEvent<HTMLButtonElement>) => {
    e.preventDefault();
    fetchNui("nui:openCameras", null, true);
  };

  return (
    <div className="p-4">
      <div className="grid mb-3 gap-3">
        <div className="col-span-12">
          <div className="flex gap-2 items-center">
            <div>
              <h1 className="font-bold text-white">
                {locale.text_manage_home}
              </h1>
              <h1 className="text-white/40 text-11">
                {locale.desc_manage_home}
              </h1>
            </div>
            <div className="select-none flex items-center justify-center text-white/40 font-medium text-13 border border-white/[0.09] bg-white/[0.01] rounded-sm ml-auto">
              <h1 className="p-1.5 px-3">{locale.text_exit}</h1>
              <h1 className="bg-white/[0.09] p-1.5 px-3">{"Escape"}</h1>
            </div>
          </div>
        </div>
        <div className="col-span-6 border border-solid border-white/[0.07] bg-white/5 rounded-3xl px-2 flex items-center">
          <div className="relative flex items-center justify-center">
            <FaLocationDot className="w-6 text-spring-green-400" />
          </div>
          <div className="flex items-center gap-2">
            <h1 className="text-11 font-medium text-white">
              {locale.text_apartment}
              {" : "}
              {inRoom.apartment_label ?? "Public Apartment"}
            </h1>
          </div>
        </div>
        <div className="col-span-6 border border-solid border-white/[0.07] bg-white/5 rounded-3xl px-2">
          <div className="flex gap-2 items-center">
            <div className="relative flex items-center justify-center">
              <img src="images/icons/time.svg" alt="time" className="w-6" />
            </div>
            <div className="flex items-center gap-2">
              <h1 className="text-11 font-medium text-white">
                {locale.text_rental_date}
              </h1>
              <h1 className="text-white/40 text-11 font-medium">
                <span className="mr-1">{locale.text_time} :</span>
                <span className="font-bold text-spring-green-400">
                  {inRoom.life_time ? locale.text_life_time : strTimediff}
                </span>
              </h1>
            </div>
            <div className="ml-auto relative flex items-center justify-center">
              <img
                src="images/icons/grid_date.svg"
                alt="grid_date"
                className="w-6"
              />
              <h1 className="absolute mt-2 text-[#282E33] text-11 font-bold">
                {inRoom.life_time ? <IoInfiniteSharp /> : timediff.days}
              </h1>
            </div>
          </div>
        </div>
      </div>
      <div className="grid grid-cols-12 gap-3">
        <div className="col-span-4 p-2 border border-white/10 rounded-sm">
          <div className="grid grid-flow-row gap-3 mb-3">
            <div className="backdrop-blur p-2 border border-solid border-white/[0.07] bg-white/10 overflow-auto">
              <div className="flex gap-2 items-center">
                <div className="relative flex items-center justify-center w-11 h-11 bg-linear-1 border border-solid border-white/[0.07]">
                  <div
                    onClick={() => setColorMenuVisible(!isOpenColorMenu)}
                    className="w-6 h-6"
                    style={{
                      backgroundColor:
                        wallColors.find(
                          (key) =>
                            key.id ===
                            parseInt(inRoom.options.tint as unknown as string)
                        )?.color || "defaultColor",
                    }}
                  ></div>
                </div>
                <div>
                  <h1 className="text-11 font-medium text-spring-green-400 shadow-spring-green-400 text-shadow">
                    {locale.text_wall_color}
                  </h1>
                  <h1 className="text-white/40 text-11 font-medium">
                    {locale.desc_wall_color}
                  </h1>
                </div>
                <button
                  className={classNames("ml-auto select-none", {
                    "-rotate-90": isOpenColorMenu,
                  })}
                  onClick={() => setColorMenuVisible(!isOpenColorMenu)}
                >
                  <div className="ml-auto w-5 h-5 flex items-center justify-end">
                    <img
                      className="w-2"
                      src="images/icons/arr_left.svg"
                      alt="arr_left"
                    />
                  </div>
                </button>
              </div>
              <div
                hidden={!isOpenColorMenu}
                className={classNames(
                  "mt-2 transition-[height] overflow-auto w-full p-1 border border-solid border-white/[0.07] bg-white/10"
                )}
              >
                <div className="flex gap-2 items-center justify-between flex-wrap">
                  {wallColors.map((value, i) => (
                    <button
                      key={i}
                      data-id={value.id}
                      onClick={handleChangeWallColor}
                      className="w-6 h-6 rounded border border-solid border-white/[0.08] hover:scale-105"
                      style={{
                        backgroundColor: value.color,
                      }}
                    ></button>
                  ))}
                </div>
              </div>
            </div>
          </div>
          <div className="grid grid-flow-row gap-3">
            {inRoom.authorized && (
              <button
                onClick={handleClickFurniture}
                className="w-full p-2 border border-solid border-white/[0.07] bg-white/10 hover:border-69E7AA transition"
              >
                <div className="flex gap-2 items-center">
                  <div className="relative flex items-center justify-center">
                    <img src="images/icons/ellipse_1.svg" alt="ellipse_1" />
                    <img
                      className="absolute"
                      src="images/icons/stairs.svg"
                      alt="stairs"
                    />
                  </div>
                  <div className="text-start">
                    <h1 className="text-11 font-medium text-spring-green-400 shadow-spring-green-400 text-shadow">
                      {locale.text_modify}
                    </h1>
                    <h1 className="text-white/50 text-11 font-medium">
                      {locale.desc_modify}
                    </h1>
                  </div>
                  <div className="ml-auto w-5 h-5 flex items-center justify-end">
                    <img
                      className="w-2"
                      src="images/icons/arr_left.svg"
                      alt="arr_left"
                    />
                  </div>
                </div>
              </button>
            )}
            {inRoom.owner && (
              <>
                <button className="p-2 border border-solid border-white/[0.07] bg-white/10 hover:border-69E7AA transition">
                  <div className="flex gap-2 items-center">
                    <div className="relative flex items-center justify-center">
                      <img src="images/icons/lock.svg" alt="lock" />
                    </div>
                    <div className="text-start">
                      <h1 className="text-11 font-medium text-spring-green-400 shadow-spring-green-400 text-shadow">
                        {locale.text_security_system}
                      </h1>
                      <h1 className="text-white/50 text-11 font-medium">
                        {locale.desc_security_system}
                      </h1>
                    </div>
                    <div className="ml-auto w-5 h-5 flex items-center justify-end">
                      <img
                        className="w-full h-full"
                        src="images/icons/ellipse_colored.svg"
                        alt="ellipse_colored"
                      />
                    </div>
                  </div>
                </button>
                <button
                  onClick={handleUpdateLights}
                  className="p-2 border border-solid border-white/[0.07] bg-white/10 hover:border-69E7AA transition"
                >
                  <div className="flex gap-2 items-center">
                    <div className="relative flex items-center justify-center">
                      <img src="images/icons/ellipse_2.svg" alt="ellipse_2" />
                      <img
                        className="absolute"
                        src="images/icons/bell.svg"
                        alt="bell"
                      />
                    </div>
                    <div className="text-start">
                      <h1 className="text-11 font-medium text-spring-green-400 shadow-spring-green-400 text-shadow">
                        {locale.text_option_lights}
                      </h1>
                      <h1 className="text-white/50 text-11 font-medium">
                        {locale.desc_option_lights}
                      </h1>
                    </div>
                    <div className="ml-auto w-5 h-5 flex items-center justify-end">
                      <img
                        className="w-full h-full"
                        src={`images/icons/ellipse_${
                          inRoom.options.lights ? "colored" : "4"
                        }.svg`}
                        alt="ellipse"
                      />
                    </div>
                  </div>
                </button>
                <button
                  onClick={handlOpenCameras}
                  className="p-2 border border-solid border-white/[0.07] bg-white/10 hover:border-69E7AA transition"
                >
                  <div className="flex gap-2 items-center">
                    <div className="relative flex items-center justify-center">
                      <img src="images/icons/ellipse_3.svg" alt="ellipse_3" />
                      <BiSolidCctv className="text-69E7AA absolute" />
                    </div>
                    <div className="text-start">
                      <h1 className="text-11 font-medium text-spring-green-400 shadow-spring-green-400 text-shadow">
                        {locale.text_cctv}
                      </h1>
                      <h1 className="text-white/50 text-11 font-medium">
                        {locale.desc_cctv}
                      </h1>
                    </div>
                    <div className="ml-auto w-5 h-5 flex items-center justify-end">
                      <img
                        className="w-2 rotate-180"
                        src="images/icons/arr_left.svg"
                        alt="arr_left"
                      />
                    </div>
                  </div>
                </button>
                <button
                  onClick={handleExitRoom}
                  className="p-2 border border-solid border-white/[0.07] bg-white/10 hover:border-69E7AA transition"
                >
                  <div className="flex gap-2 items-center">
                    <div className="relative flex items-center justify-center">
                      <img src="images/icons/lock.svg" alt="lock" />
                    </div>
                    <div className="text-start">
                      <h1 className="text-11 font-medium text-spring-green-400 shadow-spring-green-400 text-shadow">
                        {locale.text_exit_room}
                      </h1>
                      <h1 className="text-white/50 text-11 font-medium">
                        {locale.desc_exit_room}
                      </h1>
                    </div>
                    <div className="ml-auto w-5 h-5 flex items-center justify-end">
                      <img
                        className="w-2"
                        src="images/icons/arr_left.svg"
                        alt="arr_left"
                      />
                    </div>
                  </div>
                </button>
              </>
            )}
          </div>
        </div>
        <div className="col-span-8 border border-white/10 rounded-sm p-3">
          <div>
            <div className="mb-3">
              <div className="flex gap-2 items-center">
                <div>
                  <h1 className="font-medium text-white">
                    {locale.text_permissions}
                  </h1>
                  <h1 className="text-white/50 text-11 font-medium">
                    <span className="mr-1">{locale.desc_permissions}</span>
                  </h1>
                </div>
                {inRoom.owner && (
                  <div className="ml-auto">
                    <div className="flex gap-2 items-center">
                      <div>
                        <label htmlFor="perm_source_id" className="sr-only" />
                        <input
                          ref={permRef}
                          id="perm_source_id"
                          type="number"
                          placeholder={locale.text_player_id}
                          className="placeholder:text-69E7AA/60 text-white/60 text-11 font-bold ring-0 outline-none p-1.5 rounded border border-white/[0.07] bg-white/[0.09] text-ellipsis"
                        />
                      </div>
                      <div className="ml-auto mr-1 relative">
                        <button
                          onClick={handleGivePermUser}
                          className="py-1.5 px-3 rounded border border-solid border-69E7AA hover:brightness-110"
                          style={{
                            background:
                              "radial-gradient(177.24% 177.24% at 50% 50%, rgba(105, 231, 170, 0.50) 0%, rgba(0, 0, 0, 0.00) 100%)",
                          }}
                        >
                          <h1 className="text-69E7AA text-11 font-bold uppercase">
                            {locale.text_add}
                          </h1>
                        </button>
                      </div>
                    </div>
                  </div>
                )}
              </div>
            </div>
            <hr className="mb-2 border-white/[0.07]" />
            <div className="w-full flex flex-col gap-3 overflow-auto scrollbar-hide">
              {inRoom.permissions.map((mate, i) => (
                <div
                  key={i}
                  className="border border-solid border-white/[0.07] bg-white/[0.09] flex items-center p-3 backdrop-blur"
                >
                  <div className="w-1 h-6 rounded-lg bg-spring-green-500 mr-2"></div>
                  <div>
                    <h1 className="text-11 font-bold text-spring-green-500 shadow-spring-green-400 text-shadow-lg">
                      {mate.playerName}
                    </h1>
                    <h1 className="text-white/50 text-9 font-medium">
                      {locale.text_guest}
                    </h1>
                  </div>
                  {inRoom.owner && (
                    <div className="ml-auto flex items-center gap-2">
                      <span className="text-13 font-medium -mr-1 text-white/80">
                        {locale.text_furniture}
                      </span>
                      <button
                        onClick={handleAuthorizeUser}
                        data-user={mate.user}
                      >
                        {!mate.authorized ? (
                          <GrCheckbox className="w-6 h-6 text-white/40" />
                        ) : (
                          <GrCheckboxSelected className="w-6 h-6 text-spring-green-400 bg-spring-green-500/20" />
                        )}
                      </button>
                      <button
                        onClick={handleDeletePermUser}
                        data-user={mate.user}
                      >
                        <img
                          className="w-full h-full"
                          src={"images/icons/remove.svg"}
                          alt="auth_room"
                        />
                      </button>
                    </div>
                  )}
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};
